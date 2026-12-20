"""Odczyt pul Codexa i Muse bez zużycia (bez tury modelu) i zapis do pule.json.

Co robi:
  - Codex (ChatGPT Plus): uruchamia `codex app-server` (JSON-RPC po stdio, jedna wiadomość JSON na linię),
    wysyła initialize -> initialized -> account/rateLimits/read i zapisuje okna 5 h i tygodnia.
    Pole `accountId` z odpowiedzi jest celowo pomijane — nie trafia do pliku.
  - Muse: `muse usage --json`; wynik (`allowance` i `reason`) zapisywany bez interpretacji.
Oba odczyty są niezależne (błąd jednego nie psuje drugiego), każdy ma limit 25 s.

Użycie:
  python limity-pul.py [--out <ścieżka>] [--if-older-than <sekundy>] [--only codex|muse]
  --out              plik wyjściowy (domyślnie %USERPROFILE%\\.claude\\limity\\pule.json)
  --if-older-than    gdy plik --out istnieje i jest młodszy niż N s — koniec bez pracy
  --only             odczyt tylko jednego źródła (do testów); drugi klucz zostaje z poprzedniego pliku
Blokada współbieżności: <out>.lock (O_CREAT | O_EXCL); lock młodszy niż 120 s oznacza, że ktoś już pracuje.

Format wyjścia (pule.json, UTF-8, zapis atomowy):
  {"schemaVersion": 1, "updatedAt": <epoch s>,
   "codex": {"ok": true, "primary": {"usedPercent", "windowMins", "resetsAt"}, "secondary": {...},
             "reachedType": null, "planType": "plus", "resetCredits": {"available": N, "expiresAt": [epoch s]}},
   "muse": {"ok": true, "allowance": null, "reason": "server_sent_no_usage"}}
  Przy błędzie odczytu: "codex": {"ok": false, "error": "<opis ≤ 200 znaków>"} (analogicznie "muse").
Na stdout trafia tylko jedna linia podsumowania, nigdy surowe odpowiedzi.
"""
import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time

READ_TIMEOUT_S = 25
INIT_TIMEOUT_S = 10
LOCK_STALE_S = 120
CREATE_NO_WINDOW = getattr(subprocess, "CREATE_NO_WINDOW", 0)


def default_out():
    return os.path.join(os.path.expanduser("~"), ".claude", "limity", "pule.json")


def short_error(exc):
    text = str(exc) or exc.__class__.__name__
    return " ".join(text.split())[:200]


def load_json(path):
    try:
        with open(path, "r", encoding="utf-8") as fh:
            data = json.load(fh)
        return data if isinstance(data, dict) else None
    except Exception:
        return None


def stop_process(proc):
    """Kończy proces potomny: zamknięcie stdin, terminate, po 3 s kill."""
    try:
        if proc.stdin:
            proc.stdin.close()
    except Exception:
        pass
    if os.name == "nt":
        # codex.cmd uruchamia node jako proces potomny. terminate() zabiłby tylko cmd.exe i
        # taskkill /T nie widziałby już drzewa, więc najpierw domykamy całe drzewo. Gdy proces
        # już się zakończył, taskkill pominięty — PID mógł trafić do obcego procesu.
        try:
            if proc.poll() is None:
                try:
                    subprocess.run(
                        ["taskkill", "/T", "/F", "/PID", str(proc.pid)],
                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, creationflags=CREATE_NO_WINDOW, timeout=5,
                    )
                except Exception:
                    pass
                try:
                    proc.wait(timeout=3)
                except Exception:
                    pass
                if proc.poll() is None:
                    proc.kill()
        except Exception:
            pass
        return
    try:
        proc.terminate()
        proc.wait(timeout=3)
    except Exception:
        try:
            proc.kill()
            proc.wait(timeout=3)
        except Exception:
            pass


def window(raw):
    if not isinstance(raw, dict):
        return None
    return {
        "usedPercent": raw.get("usedPercent"),
        "windowMins": raw.get("windowDurationMins"),
        "resetsAt": raw.get("resetsAt"),
    }


def read_codex():
    try:
        exe = shutil.which("codex.cmd") or shutil.which("codex")
        if not exe:
            return {"ok": False, "error": "nie znaleziono polecenia codex"}
        proc = subprocess.Popen(
            [exe, "app-server"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
            text=True, encoding="utf-8", creationflags=CREATE_NO_WINDOW,
        )
    except Exception as exc:
        return {"ok": False, "error": short_error(exc)}
    lines = []
    cond = threading.Condition()

    def reader():
        try:
            for line in proc.stdout:
                with cond:
                    lines.append(line)
                    cond.notify_all()
        except Exception:
            pass
        with cond:
            cond.notify_all()

    threading.Thread(target=reader, daemon=True).start()

    def send(obj):
        proc.stdin.write(json.dumps(obj) + "\n")
        proc.stdin.flush()

    def wait_for(msg_id, deadline):
        seen = 0
        with cond:
            while True:
                while seen < len(lines):
                    line = lines[seen]
                    seen += 1
                    try:
                        msg = json.loads(line)
                    except Exception:
                        continue
                    if isinstance(msg, dict) and msg.get("id") == msg_id:
                        return msg
                remaining = deadline - time.time()
                if remaining <= 0 or proc.poll() is not None and seen >= len(lines):
                    return None
                cond.wait(min(remaining, 0.5))

    try:
        start = time.time()
        send({"jsonrpc": "2.0", "id": 1, "method": "initialize",
              "params": {"clientInfo": {"name": "limity-pul", "version": "1.0.0"}}})
        if wait_for(1, start + INIT_TIMEOUT_S) is None:
            return {"ok": False, "error": "brak odpowiedzi na initialize"}
        send({"jsonrpc": "2.0", "method": "initialized", "params": {}})
        send({"jsonrpc": "2.0", "id": 2, "method": "account/rateLimits/read", "params": {}})
        msg = wait_for(2, start + READ_TIMEOUT_S)
        if msg is None:
            return {"ok": False, "error": "brak odpowiedzi na account/rateLimits/read"}
        if msg.get("error"):
            err = msg["error"]
            return {"ok": False, "error": short_error(err.get("message") if isinstance(err, dict) else err)}
        result = msg.get("result") or {}
        limits = result.get("rateLimits") or {}
        credits_raw = result.get("rateLimitResetCredits") or {}
        expires = [c.get("expiresAt") for c in (credits_raw.get("credits") or []) if isinstance(c, dict)]
        return {
            "ok": True,
            "primary": window(limits.get("primary")),
            "secondary": window(limits.get("secondary")),
            "reachedType": limits.get("rateLimitReachedType"),
            "planType": limits.get("planType"),
            "resetCredits": {"available": credits_raw.get("availableCount"), "expiresAt": expires},
        }
    except Exception as exc:
        return {"ok": False, "error": short_error(exc)}
    finally:
        stop_process(proc)


def read_muse():
    try:
        exe = shutil.which("muse")
        if not exe:
            return {"ok": False, "error": "nie znaleziono polecenia muse"}
        done = subprocess.run(
            [exe, "usage", "--json"], capture_output=True, text=True, encoding="utf-8",
            timeout=READ_TIMEOUT_S, creationflags=CREATE_NO_WINDOW, stdin=subprocess.DEVNULL,
        )
        if done.returncode != 0:
            return {"ok": False, "error": (done.stderr or "").strip()[:120] or f"kod wyjścia {done.returncode}"}
        data = json.loads(done.stdout)
        if not isinstance(data, dict):
            return {"ok": False, "error": "nieoczekiwany kształt odpowiedzi muse usage"}
        res = {"ok": True, "allowance": data.get("allowance")}
        if "reason" in data:
            res["reason"] = data["reason"]
        return res
    except subprocess.TimeoutExpired:
        return {"ok": False, "error": "przekroczono limit czasu muse usage"}
    except Exception as exc:
        return {"ok": False, "error": short_error(exc)}


def acquire_lock(lock_path):
    for _ in range(2):
        try:
            fd = os.open(lock_path, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
            os.close(fd)
            return True
        except FileExistsError:
            try:
                age = time.time() - os.path.getmtime(lock_path)
            except OSError:
                continue
            if age < LOCK_STALE_S:
                return False
            try:
                os.remove(lock_path)
            except OSError:
                return False
        except OSError:
            return False
    return False


def write_atomic(path, data):
    directory = os.path.dirname(os.path.abspath(path))
    os.makedirs(directory, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix=".pule-", suffix=".tmp", dir=directory)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            json.dump(data, fh, ensure_ascii=False)
        os.replace(tmp, path)
    except Exception:
        try:
            os.remove(tmp)
        except OSError:
            pass
        raise


def main():
    parser = argparse.ArgumentParser(description="Odczyt pul Codexa i Muse do pule.json")
    parser.add_argument("--out", default=default_out())
    parser.add_argument("--if-older-than", type=float, default=None, dest="older")
    parser.add_argument("--only", choices=["codex", "muse"], default=None)
    args = parser.parse_args()
    out = os.path.abspath(args.out)

    previous = load_json(out)
    if args.older is not None and previous is not None:
        updated = previous.get("updatedAt")
        if isinstance(updated, (int, float)) and time.time() - updated < args.older:
            return 0

    os.makedirs(os.path.dirname(out), exist_ok=True)
    lock = out + ".lock"
    if not acquire_lock(lock):
        return 0
    try:
        result = {"schemaVersion": 1, "updatedAt": int(time.time())}
        prev = previous or {}
        results = {}
        threads = []
        for key, fn in (("codex", read_codex), ("muse", read_muse)):
            if args.only and args.only != key:
                if key in prev:
                    result[key] = prev[key]
                continue

            def run(k=key, f=fn):
                results[k] = f()

            thread = threading.Thread(target=run)
            thread.start()
            threads.append(thread)
        for thread in threads:
            thread.join()
        for key in ("codex", "muse"):
            if key in results:
                result[key] = results[key]
        write_atomic(out, {k: result[k] for k in ("schemaVersion", "updatedAt", "codex", "muse") if k in result})
        parts = [f"{k} {'ok' if result[k].get('ok') else 'błąd'}" for k in ("codex", "muse") if k in result]
        print(", ".join(parts))
    finally:
        try:
            os.remove(lock)
        except OSError:
            pass
    return 0


if __name__ == "__main__":
    sys.exit(main())
