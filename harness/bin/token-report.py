"""token-report.py — raport zuzycia tokenow per silnik/model dla zadania ADO.

Liczy wylacznie z zapisow na dysku (transkrypty Claude Code, rollouty Codexa,
sesje muse/Spark) dla zadan rozpoczetych markerem `start`. Bez trybu
historycznego: liczy tylko to, co zaszlo po `startedAt` markera.

Przyklady:

    python %USERPROFILE%\\.claude\\bin\\token-report.py start --task 1573 --title "Klienci wlasciciela"
    python %USERPROFILE%\\.claude\\bin\\token-report.py report --task 1573
    python %USERPROFILE%\\.claude\\bin\\token-report.py report --task 1573 --json

Marker zadania: %USERPROFILE%\\.claude\\worker-status\\tasks\\<workItemId>.json
"""

from __future__ import annotations

import argparse
import glob
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

SCHEMA_VERSION = 1

# Znane typy agentow Claude Code (etykieta uzywana, gdy meta.json jest czytelny;
# nieznany/brakujacy typ i tak spada na fallback "agent" - lista jest tylko
# dokumentacyjna, nie filtruje niczego).
KNOWN_AGENT_TYPES = {"wykonawca", "tester", "mechanik", "zwiadowca", "audytor-a11y"}


# --------------------------------------------------------------------------- #
# Wspolne narzedzia
# --------------------------------------------------------------------------- #


def claude_home() -> Path:
    return Path(os.environ["USERPROFILE"]) / ".claude"


def codex_home() -> Path:
    return Path(os.environ["USERPROFILE"]) / ".codex"


def muse_session_roots() -> list[str]:
    """Katalogi bazowe sesji muse (Spark): natywny Windows i WSL widziany z Windows.

    Od 2026-11-01 muse dziala tez natywnie na Windows (worker-run.ps1
    -MuseHost windows) i zapisuje sesje w %USERPROFILE%\\.local\\share\\muse\\sessions.
    Szukamy katalogu po workerSessionId (unikalny w obu magazynach), wiec
    pierwszy katalog, w ktorym istnieje, wygrywa.

    Dla WSL uzywamy ukosnikow "/", nie "\\": zweryfikowane, ze UNC z odwrotnymi
    ukosnikami (\\\\wsl.localhost\\Ubuntu\\...) bywa nieodnajdywane przez
    os.path.exists() w niektorych powloklach, podczas gdy forma z "/" dziala
    zawsze (Windows API akceptuje oba separatory); \\\\wsl$\\... to
    udokumentowany fallback starszych buildow WSL.
    """
    return [
        str(Path(os.environ["USERPROFILE"]) / ".local" / "share" / "muse" / "sessions"),
        "//wsl.localhost/Ubuntu/home/damian/.local/share/muse/sessions",
        "//wsl$/Ubuntu/home/damian/.local/share/muse/sessions",
    ]


def now_iso() -> str:
    dt = datetime.now(timezone.utc)
    return dt.strftime("%Y-%m-%dT%H:%M:%S.") + f"{dt.microsecond // 1000:03d}Z"


def parse_iso(ts: str) -> datetime:
    """Parsuje znacznik czasu ISO 8601 z 'Z' na aware datetime (UTC)."""
    return datetime.fromisoformat(ts.replace("Z", "+00:00"))


def fmt_number(n: int) -> str:
    """Separator tysiecy - spacja, np. 12 729 600."""
    return f"{n:,}".replace(",", " ")


def truncate(text: str, limit: int = 48) -> str:
    if text is None:
        return "—"
    if len(text) <= limit:
        return text
    return text[: limit - 1] + "…"


def read_jsonl(path: Path):
    """Czyta plik JSONL linia po linii, bez ladowania calego pliku do pamieci.

    Pliki bywaja w trakcie zapisu (sesja wciaz trwa) - linie niekompletne albo
    uszkodzone sa pomijane po cichu.
    """
    try:
        fh = open(path, "r", encoding="utf-8")
    except OSError:
        return
    with fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            try:
                yield json.loads(line)
            except json.JSONDecodeError:
                continue


def empty_totals() -> dict:
    return {
        "calls": 0,
        "input": 0,
        "cache_write": 0,
        "cache_read": 0,
        "output": 0,
        "thinking": 0,
        "total": 0,
    }


def add_totals(dst: dict, src: dict) -> None:
    for key in ("calls", "input", "cache_write", "cache_read", "output", "thinking", "total"):
        dst[key] += src[key]


# --------------------------------------------------------------------------- #
# Marker zadania
# --------------------------------------------------------------------------- #


def tasks_dir() -> Path:
    return claude_home() / "worker-status" / "tasks"


def marker_path(task: str) -> Path:
    return tasks_dir() / f"{task}.json"


def write_marker(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = path.with_suffix(path.suffix + ".tmp")
    tmp_path.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    os.replace(tmp_path, path)


def load_marker(task: str) -> dict:
    path = marker_path(task)
    if not path.exists():
        print(
            f"token-report: brak markera dla zadania '{task}' ({path}). "
            f"Uruchom najpierw 'start --task {task}'.",
            file=sys.stderr,
        )
        sys.exit(2)
    return json.loads(path.read_text(encoding="utf-8"))


def cmd_start(args: argparse.Namespace) -> None:
    session_id = os.environ.get("CLAUDE_CODE_SESSION_ID")
    if not session_id:
        print(
            "token-report: brak zmiennej srodowiskowej CLAUDE_CODE_SESSION_ID - "
            "polecenie musi byc uruchomione z wnetrza sesji Claude Code.",
            file=sys.stderr,
        )
        sys.exit(2)

    path = marker_path(args.task)
    if path.exists():
        marker = json.loads(path.read_text(encoding="utf-8"))
        if session_id not in marker.get("sessions", []):
            marker.setdefault("sessions", []).append(session_id)
            write_marker(path, marker)
            print(f"token-report: dopisano sesje {session_id} do markera zadania #{args.task}.")
        else:
            print(f"token-report: sesja {session_id} jest juz w markerze zadania #{args.task}.")
        return

    try:
        work_item: object = int(args.task)
    except ValueError:
        work_item = args.task

    marker = {
        "schemaVersion": SCHEMA_VERSION,
        "workItem": work_item,
        "title": args.title or "",
        "startedAt": now_iso(),
        "sessions": [session_id],
    }
    write_marker(path, marker)
    print(f"token-report: utworzono marker zadania #{args.task} ({path}).")


# --------------------------------------------------------------------------- #
# Claude Code
# --------------------------------------------------------------------------- #


def find_claude_session_files(session_id: str) -> tuple[Path | None, Path | None]:
    """Zwraca (plik_glowny, katalog_subagentow) dla danej sesji Claude Code.

    Slug katalogu projektu bywa w roznej wielkosci liter, wiec szukamy globem
    zamiast wyliczac slug z cwd.
    """
    pattern = str(claude_home() / "projects" / "*" / f"{session_id}.jsonl")
    matches = glob.glob(pattern)
    if not matches:
        return None, None
    main_file = Path(matches[0])
    subagents_dir = main_file.parent / session_id / "subagents"
    return main_file, subagents_dir if subagents_dir.is_dir() else None


def load_agent_type(meta_path: Path) -> str:
    try:
        data = json.loads(meta_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return "agent"
    return data.get("agentType") or "agent"


def sum_claude(sessions: list[str], started_at: datetime, rows: dict, warnings: list[str]) -> dict:
    """Sumuje zuzycie Claude Code dla listy sesji, od started_at.

    `rows` to slownik (model, rola, effort) -> totals, uzupelniany w miejscu.
    Zwraca sumaryczne totals dla calego silnika.
    """
    engine_total = empty_totals()
    seen_request_ids: set[str] = set()

    for session_id in sessions:
        main_file, subagents_dir = find_claude_session_files(session_id)
        if main_file is None:
            warnings.append(f"⚠ sesja Claude {session_id} — brak pliku transkryptu, pominieto")
            continue

        _accumulate_claude_file(main_file, "architekt", started_at, seen_request_ids, rows, engine_total)

        if subagents_dir is not None:
            for agent_file in sorted(subagents_dir.glob("agent-*.jsonl")):
                meta_file = agent_file.with_suffix("").with_suffix(".meta.json")
                role = load_agent_type(meta_file)
                _accumulate_claude_file(agent_file, role, started_at, seen_request_ids, rows, engine_total)

    return engine_total


def _accumulate_claude_file(
    path: Path,
    role: str,
    started_at: datetime,
    seen_request_ids: set[str],
    rows: dict,
    engine_total: dict,
) -> None:
    # Claude Code zapisuje jedna odpowiedz w kilku liniach (po jednej na blok
    # tresci) z tym samym requestId. Wejscie i cache sa w nich jednakowe, ale
    # `output_tokens` to stan z poczatku strumienia (np. 3), a wartosc koncowa
    # (np. 355) niesie dopiero ostatnia linia — liczymy wiec ostatnia linie
    # zadania w pliku. Miedzy plikami nadal wygrywa pierwszy plik.
    last_by_request: dict[str, dict] = {}
    for rec in read_jsonl(path):
        if rec.get("type") != "assistant":
            continue

        ts_raw = rec.get("timestamp")
        if not ts_raw:
            continue
        try:
            ts = parse_iso(ts_raw)
        except ValueError:
            continue
        if ts < started_at:
            continue

        message = rec.get("message") or {}
        request_id = rec.get("requestId") or message.get("id")
        if not request_id or request_id in seen_request_ids:
            continue
        last_by_request[request_id] = rec

    for request_id, rec in last_by_request.items():
        seen_request_ids.add(request_id)
        message = rec.get("message") or {}
        model = message.get("model") or "—"
        effort = rec.get("effort")
        effort_label = effort if effort else "—"

        usage = message.get("usage") or {}
        thinking = (usage.get("output_tokens_details") or {}).get("thinking_tokens", 0) or 0

        totals = empty_totals()
        totals["calls"] = 1
        totals["input"] = usage.get("input_tokens", 0) or 0
        totals["cache_write"] = usage.get("cache_creation_input_tokens", 0) or 0
        totals["cache_read"] = usage.get("cache_read_input_tokens", 0) or 0
        totals["output"] = usage.get("output_tokens", 0) or 0
        totals["thinking"] = thinking
        totals["total"] = totals["input"] + totals["cache_write"] + totals["cache_read"] + totals["output"]

        key = (model, role, effort_label)
        rows.setdefault(key, empty_totals())
        add_totals(rows[key], totals)
        add_totals(engine_total, totals)


# --------------------------------------------------------------------------- #
# Przebiegi zewnetrzne (worker-status) — wspolne dla Codexa i Sparka
# --------------------------------------------------------------------------- #


def load_worker_records(sessions: set[str], started_at: datetime) -> list[dict]:
    status_dir = claude_home() / "worker-status"
    if not status_dir.is_dir():
        return []
    records = []
    for path in sorted(status_dir.glob("*.json")):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if data.get("sessionId") not in sessions:
            continue
        rec_started_raw = data.get("startedAt")
        if not rec_started_raw:
            continue
        try:
            rec_started = parse_iso(rec_started_raw)
        except ValueError:
            continue
        if rec_started < started_at:
            continue
        data["_statePath"] = str(path)
        records.append(data)
    return records


def _dates_to_check(record: dict) -> list[tuple[str, str, str]]:
    """Zwraca liste (YYYY, MM, DD) do przeszukania — dzien startedAt i finishedAt,
    kazdy w UTC i w czasie lokalnym.

    Rekord stanu niesie czas UTC, a Codex i muse zakladaja katalog sesji pod data
    LOKALNA: przebieg z 2026-09-22T22:49Z lezy w sessions/2026/09/23 (00:49 czasu
    polskiego). Sama data UTC gubila kazdy przebieg ruszajacy miedzy polnoca
    lokalna a polnoca UTC — raport pokazywal go jako ostrzezenie z zerowym
    zuzyciem (zmierzone 2026-09-23 na Codexie i na Sparku)."""
    out: list[tuple[str, str, str]] = []
    for field in ("startedAt", "finishedAt"):
        raw = record.get(field)
        if not raw:
            continue
        try:
            dt = parse_iso(raw)
        except ValueError:
            continue
        for moment in (dt, dt.astimezone()):
            key = (f"{moment.year:04d}", f"{moment.month:02d}", f"{moment.day:02d}")
            if key not in out:
                out.append(key)
    return out


# --------------------------------------------------------------------------- #
# Codex
# --------------------------------------------------------------------------- #


def sum_codex(
    worker_records: list[dict],
    rows: dict,
    warnings: list[str],
) -> tuple[dict, dict | None]:
    engine_total = empty_totals()
    last_rate_limits: dict | None = None
    last_rate_limits_ts: datetime | None = None

    for record in worker_records:
        worker_session_id = record.get("workerSessionId")
        title = truncate(record.get("title") or "—")
        if not worker_session_id:
            warnings.append(f"⚠ {record.get('id')} — brak workerSessionId, nie policzono")
            continue

        files = _find_codex_thread_files(worker_session_id, _dates_to_check(record))
        if not files:
            warnings.append(f"⚠ {record.get('id')} — nie znaleziono rollouta Codexa dla {worker_session_id}")
            continue

        for path in files:
            model = None
            effort = None
            for rec in read_jsonl(path):
                rtype = rec.get("type")
                if rtype == "turn_context":
                    payload = rec.get("payload") or {}
                    model = payload.get("model") or model
                    effort = payload.get("effort") or effort
                elif rtype == "token_usage_record":
                    payload = rec.get("payload") or {}
                    usage = payload.get("usage") or {}
                    input_tokens = usage.get("input_tokens", 0) or 0
                    cached = usage.get("cached_input_tokens", 0) or 0

                    totals = empty_totals()
                    totals["calls"] = 1
                    totals["input"] = input_tokens - cached
                    totals["cache_write"] = usage.get("cache_write_input_tokens", 0) or 0
                    totals["cache_read"] = cached
                    totals["output"] = usage.get("output_tokens", 0) or 0
                    totals["thinking"] = usage.get("reasoning_output_tokens", 0) or 0
                    totals["total"] = (
                        totals["input"] + totals["cache_write"] + totals["cache_read"] + totals["output"]
                    )

                    key = (model or "—", title, effort or "—")
                    rows.setdefault(key, empty_totals())
                    add_totals(rows[key], totals)
                    add_totals(engine_total, totals)
                elif rtype == "event_msg":
                    payload = rec.get("payload") or {}
                    if payload.get("type") != "token_count":
                        continue
                    rate_limits = payload.get("rate_limits")
                    if not rate_limits:
                        continue
                    ts_raw = rec.get("timestamp")
                    try:
                        ts = parse_iso(ts_raw) if ts_raw else None
                    except ValueError:
                        ts = None
                    if ts is not None and (last_rate_limits_ts is None or ts > last_rate_limits_ts):
                        last_rate_limits_ts = ts
                        last_rate_limits = rate_limits

    return engine_total, last_rate_limits


def _find_codex_thread_files(worker_session_id: str, dates: list[tuple[str, str, str]]) -> list[Path]:
    day_dirs = [codex_home() / "sessions" / y / m / d for (y, m, d) in dates]
    day_dirs = [d for d in day_dirs if d.is_dir()]
    if not day_dirs:
        return []

    parent_files: list[Path] = []
    all_files: list[Path] = []
    for day_dir in day_dirs:
        for path in day_dir.glob(f"rollout-*-{worker_session_id}.jsonl"):
            parent_files.append(path)
        all_files.extend(day_dir.glob("rollout-*.jsonl"))

    child_files: list[Path] = []
    for path in all_files:
        if path in parent_files:
            continue
        first = _first_json_line(path)
        if first is None:
            continue
        if first.get("type") != "session_meta":
            continue
        payload = first.get("payload") or {}
        if payload.get("parent_thread_id") == worker_session_id:
            child_files.append(path)

    return parent_files + child_files


def _first_json_line(path: Path) -> dict | None:
    try:
        with open(path, "r", encoding="utf-8") as fh:
            for line in fh:
                line = line.strip()
                if not line:
                    continue
                try:
                    return json.loads(line)
                except json.JSONDecodeError:
                    return None
    except OSError:
        return None
    return None


# --------------------------------------------------------------------------- #
# Spark (muse)
# --------------------------------------------------------------------------- #


def sum_spark(worker_records: list[dict], rows: dict, warnings: list[str]) -> dict:
    engine_total = empty_totals()

    for record in worker_records:
        worker_session_id = record.get("workerSessionId")
        title = truncate(record.get("title") or "—")
        effort = record.get("effort") or "—"

        if not worker_session_id:
            warnings.append(f"⚠ {record.get('id')} — brak workerSessionId, nie policzono")
            continue

        session_dir = _find_spark_session_dir(worker_session_id, _dates_to_check(record))
        if session_dir is None:
            warnings.append(f"⚠ {record.get('id')} — nie znaleziono sesji muse dla {worker_session_id}")
            continue

        files = [session_dir / "session.jsonl"]
        files.extend(sorted((session_dir / "subagent").glob("*/session.jsonl")))

        model = record.get("model") or "—"

        for path in files:
            for rec in read_jsonl(path):
                payload = rec.get("payload")
                if not isinstance(payload, dict):
                    continue
                event = payload.get("event")
                if not isinstance(event, dict) or event.get("kind") != "model_completed":
                    continue

                rec_model = event.get("model") or model
                usage = event.get("usage") or {}
                cached = usage.get("cached_tokens", 0) or 0
                input_tokens = usage.get("input_tokens", 0) or 0

                totals = empty_totals()
                totals["calls"] = 1
                totals["input"] = input_tokens - cached
                totals["cache_write"] = usage.get("cache_write_tokens", 0) or 0
                totals["cache_read"] = cached
                totals["output"] = usage.get("output_tokens", 0) or 0
                totals["thinking"] = usage.get("reasoning_tokens", 0) or 0
                totals["total"] = totals["input"] + totals["cache_write"] + totals["cache_read"] + totals["output"]

                key = (rec_model, title, effort)
                rows.setdefault(key, empty_totals())
                add_totals(rows[key], totals)
                add_totals(engine_total, totals)

    return engine_total


def _find_spark_session_dir(worker_session_id: str, dates: list[tuple[str, str, str]]) -> Path | None:
    for root in muse_session_roots():
        for (y, m, d) in dates:
            candidate = Path(f"{root}/{y}/{m}/{d}/{worker_session_id}")
            if candidate.is_dir():
                return candidate
    return None


# --------------------------------------------------------------------------- #
# Gemini (Antigravity CLI "agy")
# --------------------------------------------------------------------------- #

_GEMINI_STEP_UPDATE_RE = re.compile(r'"event"\s*:\s*"step_update"')
_GEMINI_USAGE_RE = re.compile(r'"usage"\s*:')
_GEMINI_RESULT_EVENT_RE = re.compile(r'"event"\s*:\s*"result"')


def _strip_stderr_prefix(line: str) -> str:
    """Zdejmuje nasz wlasny prefiks '[stderr] ' dodawany przez worker-run.ps1
    przy rejestracji ErrorDataReceived - gemini/agy pisze NDJSON na stdout, ale
    ewentualne linie stderr (np. diagnostyka CLI) trafiaja do tego samego logu
    z tym prefiksem."""
    if line.startswith("[stderr] "):
        return line[len("[stderr] "):]
    return line


def _last_gemini_result_event(log_path: Path) -> tuple[dict | None, int]:
    """Zwraca sparsowany JSON OSTATNIEJ linii logu zawierajacej zdarzenie
    "result", i przy okazji liczy wywolania "step_update" z "usage" (potrzebne
    do totals["calls"]). Zwraca (result_event, calls) - result_event bywa None,
    gdy zdarzenie 'result' nigdy nie wystapilo (log z przerwanego/zabitego
    przebiegu)."""
    last_result: dict | None = None
    calls = 0
    try:
        with open(log_path, "r", encoding="utf-8") as fh:
            for raw_line in fh:
                line = raw_line.strip()
                if not line:
                    continue
                clean = _strip_stderr_prefix(line)

                if _GEMINI_STEP_UPDATE_RE.search(clean) and _GEMINI_USAGE_RE.search(clean):
                    calls += 1

                if not _GEMINI_RESULT_EVENT_RE.search(clean):
                    continue
                try:
                    parsed = json.loads(clean)
                except json.JSONDecodeError:
                    continue
                if parsed.get("event") == "result":
                    last_result = parsed
    except OSError:
        return None, calls
    return last_result, calls


def sum_gemini(worker_records: list[dict], rows: dict, warnings: list[str]) -> dict:
    engine_total = empty_totals()

    for record in worker_records:
        title = truncate(record.get("title") or "—")
        model = record.get("model") or "—"
        effort = record.get("effort") or "—"

        log_path_raw = record.get("logPath")
        log_path = Path(log_path_raw) if log_path_raw else None
        if log_path is None or not log_path.is_file():
            warnings.append(f"⚠ {record.get('id')} — brak zdarzenia result w logu Gemini, nie policzono")
            continue

        last_result, calls = _last_gemini_result_event(log_path)
        if last_result is None:
            warnings.append(f"⚠ {record.get('id')} — brak zdarzenia result w logu Gemini, nie policzono")
            continue

        usage = (last_result.get("result") or {}).get("usage") or {}
        input_tokens = usage.get("input_tokens", 0) or 0
        cache_read = usage.get("cache_read_tokens", 0) or 0
        output_tokens = usage.get("output_tokens", 0) or 0
        thinking = usage.get("thinking_tokens", 0) or 0

        totals = empty_totals()
        totals["calls"] = max(calls, 1)
        totals["input"] = input_tokens
        totals["cache_write"] = 0
        totals["cache_read"] = cache_read
        totals["output"] = output_tokens
        totals["thinking"] = thinking
        totals["total"] = input_tokens + cache_read + output_tokens

        key = (model, title, effort)
        rows.setdefault(key, empty_totals())
        add_totals(rows[key], totals)
        add_totals(engine_total, totals)

    return engine_total


# --------------------------------------------------------------------------- #
# Renderowanie
# --------------------------------------------------------------------------- #

TABLE1_HEADER = ["Silnik", "Model", "wywołań", "input", "cache write", "cache read", "output", "w tym thinking", "razem"]
TABLE2_HEADER = ["Silnik", "Model", "Rola/Brief", "Effort", "wywołań", "input", "cache write", "cache read", "output", "w tym thinking", "razem"]


def _model_totals_from_rows(rows: dict) -> dict:
    """Sumuje wiersze (model, rola, effort) -> totals do (model) -> totals."""
    by_model: dict[str, dict] = {}
    for (model, _role, _effort), totals in rows.items():
        by_model.setdefault(model, empty_totals())
        add_totals(by_model[model], totals)
    return by_model


def render_markdown(report: dict) -> str:
    lines: list[str] = []

    # --- Tabela 1: Per silnik i model -------------------------------------
    lines.append("## Per silnik i model")
    lines.append("")
    lines.append("| " + " | ".join(TABLE1_HEADER) + " |")
    lines.append("|" + "|".join(["---"] * len(TABLE1_HEADER)) + "|")

    grand_total = empty_totals()
    for engine_name in ("Claude", "Codex", "Spark", "Gemini"):
        engine = report["engines"][engine_name.lower()]
        by_model = _model_totals_from_rows(engine["rows"])
        if not by_model:
            lines.append(_table1_row(engine_name, "—", empty_totals()))
            continue
        for model in sorted(by_model):
            lines.append(_table1_row(engine_name, model, by_model[model]))
        lines.append(_table1_row(f"**{engine_name} razem**", "—", engine["total"], bold=True))
        add_totals(grand_total, engine["total"])

    lines.append(_table1_row("**RAZEM**", "—", grand_total, bold=True))
    lines.append("")

    # --- Tabela 2: Szczegoly ------------------------------------------------
    lines.append("## Szczegóły — kto spalił")
    lines.append("")
    lines.append("| " + " | ".join(TABLE2_HEADER) + " |")
    lines.append("|" + "|".join(["---"] * len(TABLE2_HEADER)) + "|")

    for engine_name in ("Claude", "Codex", "Spark", "Gemini"):
        engine = report["engines"][engine_name.lower()]
        detail_rows = sorted(engine["rows"].items(), key=lambda kv: kv[1]["total"], reverse=True)
        for (model, role, effort), totals in detail_rows:
            lines.append(_table2_row(engine_name, model, role, effort, totals))
    lines.append("")

    # --- Linia limitow Codexa -----------------------------------------------
    rate_limits = report["engines"]["codex"].get("rateLimits")
    if rate_limits:
        primary = rate_limits.get("primary") or {}
        secondary = rate_limits.get("secondary") or {}
        lines.append(
            "limit Codexa po ostatnim przebiegu: 5 h "
            f"{primary.get('used_percent', '—')} % · tydzień {secondary.get('used_percent', '—')} %"
        )
        lines.append("")

    # --- Stopka ---------------------------------------------------------------
    started_local = parse_iso(report["startedAt"]).astimezone().strftime("%Y-%m-%d %H:%M")
    footer = (
        f"Zadanie #{report['task']} · od {started_local} · "
        f"sesje: {len(report['sessions'])} · przebiegi zewnętrzne: {report['externalRunsCount']}"
    )
    lines.append(footer)

    for warning in report["warnings"]:
        lines.append(warning)

    return "\n".join(lines)


def _table1_row(engine_cell: str, model_cell: str, totals: dict, bold: bool = False) -> str:
    cells = [
        engine_cell,
        model_cell,
        fmt_number(totals["calls"]),
        fmt_number(totals["input"]),
        fmt_number(totals["cache_write"]),
        fmt_number(totals["cache_read"]),
        fmt_number(totals["output"]),
        fmt_number(totals["thinking"]),
        fmt_number(totals["total"]),
    ]
    if bold:
        cells = [f"**{c}**" if i in (2, 3, 4, 5, 6, 7, 8) else c for i, c in enumerate(cells)]
    return "| " + " | ".join(cells) + " |"


def _table2_row(engine: str, model: str, role: str, effort: str, totals: dict) -> str:
    cells = [
        engine,
        model,
        role,
        effort,
        fmt_number(totals["calls"]),
        fmt_number(totals["input"]),
        fmt_number(totals["cache_write"]),
        fmt_number(totals["cache_read"]),
        fmt_number(totals["output"]),
        fmt_number(totals["thinking"]),
        fmt_number(totals["total"]),
    ]
    return "| " + " | ".join(cells) + " |"


# --------------------------------------------------------------------------- #
# report
# --------------------------------------------------------------------------- #


def cmd_report(args: argparse.Namespace) -> None:
    marker = load_marker(args.task)
    started_at = parse_iso(marker["startedAt"])
    sessions = marker.get("sessions", [])

    warnings: list[str] = []

    claude_rows: dict = {}
    claude_total = sum_claude(sessions, started_at, claude_rows, warnings)

    worker_records = load_worker_records(set(sessions), started_at)
    # Przebieg, ktory nie doszedl do 'done', tez wchodzi do sum (liczy sie to, co
    # zdazyl zapisac), ale ma byc widoczny - inaczej "0 tokenow, bo padl przed
    # modelem" wyglada identycznie jak przebieg, ktorego nigdy nie bylo.
    for record in worker_records:
        status = record.get("status")
        if status != "done":
            warnings.append(
                f"⚠ {record.get('id')} — przebieg zakonczony jako '{status}' "
                f"(exitCode {record.get('exitCode')}); policzono tylko to, co zdazyl zapisac"
            )
    codex_records = [r for r in worker_records if r.get("engine") == "codex"]
    spark_records = [r for r in worker_records if r.get("engine") == "spark"]
    gemini_records = [r for r in worker_records if r.get("engine") == "gemini"]

    codex_rows: dict = {}
    codex_total, rate_limits = sum_codex(codex_records, codex_rows, warnings)

    spark_rows: dict = {}
    spark_total = sum_spark(spark_records, spark_rows, warnings)

    gemini_rows: dict = {}
    gemini_total = sum_gemini(gemini_records, gemini_rows, warnings)

    report = {
        "task": marker.get("workItem", args.task),
        "startedAt": marker["startedAt"],
        "sessions": sessions,
        "externalRunsCount": len(worker_records),
        "engines": {
            "claude": {"rows": claude_rows, "total": claude_total},
            "codex": {"rows": codex_rows, "total": codex_total, "rateLimits": rate_limits},
            "spark": {"rows": spark_rows, "total": spark_total},
            "gemini": {"rows": gemini_rows, "total": gemini_total},
        },
        "warnings": warnings,
    }

    if args.json:
        print(json.dumps(_report_to_json(report), ensure_ascii=False, indent=2))
    else:
        print(render_markdown(report))


def _report_to_json(report: dict) -> dict:
    def rows_to_json(rows: dict) -> list[dict]:
        out = []
        for (model, role, effort), totals in sorted(rows.items(), key=lambda kv: kv[1]["total"], reverse=True):
            out.append({"model": model, "role": role, "effort": effort, **totals})
        return out

    engines_json = {}
    for name, engine in report["engines"].items():
        by_model = dict(_model_totals_from_rows(engine["rows"]).items())
        entry = {
            "models": by_model,
            "rows": rows_to_json(engine["rows"]),
            "total": engine["total"],
        }
        if "rateLimits" in engine:
            entry["rateLimits"] = engine["rateLimits"]
        engines_json[name] = entry

    grand_total = empty_totals()
    for engine in report["engines"].values():
        add_totals(grand_total, engine["total"])

    return {
        "task": report["task"],
        "startedAt": report["startedAt"],
        "sessions": report["sessions"],
        "engines": engines_json,
        "total": grand_total,
        "warnings": report["warnings"],
    }


# --------------------------------------------------------------------------- #
# main
# --------------------------------------------------------------------------- #


def main() -> None:
    # Konsola Windows bywa w starszym kodowaniu (np. cp1250 pod Polska
    # lokalizacja) - bez tego "⚠"/"·" i polskie znaki wywalaja
    # UnicodeEncodeError zamiast sie wypisac. reconfigure() jest dostepne od
    # Pythona 3.7, wiec dziala tak samo pod PowerShell 5.1, jak i pwsh 7.
    for stream in (sys.stdout, sys.stderr):
        try:
            stream.reconfigure(encoding="utf-8")
        except (AttributeError, ValueError):
            pass

    parser = argparse.ArgumentParser(description="Raport zuzycia tokenow per silnik i model.")
    subparsers = parser.add_subparsers(dest="command", required=True)

    start_parser = subparsers.add_parser("start", help="Utworz lub zaktualizuj marker zadania.")
    start_parser.add_argument("--task", required=True, help="Numer PBI/Buga (workItemId).")
    start_parser.add_argument("--title", default="", help="Tytul work itemu.")
    start_parser.set_defaults(func=cmd_start)

    report_parser = subparsers.add_parser("report", help="Wypisz raport zuzycia tokenow.")
    report_parser.add_argument("--task", required=True, help="Numer PBI/Buga (workItemId).")
    report_parser.add_argument("--json", action="store_true", help="Wypisz jako JSON zamiast Markdown.")
    report_parser.set_defaults(func=cmd_report)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
