#!/bin/sh
# dtcode-guard-ro - straznik konta Gemini B (WSL, uzytkownik gemini2): TYLKO ODCZYT.
# Od 2026-11-02 lista DOZWOLONYCH narzedzi zamiast listy zakazanych: matcher ".*"
# w hooks.json kieruje tu kazde wywolanie narzedzia. Narzedzie odczytu dostaje "ask"
# (decyzje podejmuja reguly uprawnien z settings.json: read_file tylko w
# /mnt/d/projects/DTCode, read_url), kazde inne - "deny". Powod zmiany: agy 1.4.x
# zmienil wewnetrzne nazwy narzedzi (zapis to "write_file", nie "write_to_file"),
# wiec lista zakazanych nazw przestala cokolwiek lapac - lista dozwolonych jest
# odporna na takie zmiany. Blad parsowania albo awaria Pythona = deny (fail closed).
# Kontrakt: stdin = {"toolCall":{"name":"...","args":{...}}},
# stdout = {"decision":"allow|deny|ask","reason":"..."}.
# Dziennik decyzji: ~/.gemini/config/hooks/dtcode-guard-ro.log (nazwa narzedzia i decyzja).
/usr/bin/python3 -I -S -c '
import json, sys, os, datetime
ALLOW = {"read_file", "view_file", "list_dir", "find_by_name", "grep_search",
         "read_url", "read_url_content", "search_web"}
name = None
try:
    payload = json.load(sys.stdin)
    call = payload.get("toolCall") if isinstance(payload, dict) else None
    if isinstance(call, dict):
        name = call.get("name")
except Exception:
    name = None
decision = "ask" if isinstance(name, str) and name in ALLOW else "deny"
try:
    log = os.path.join(os.path.expanduser("~"), ".gemini", "config", "hooks", "dtcode-guard-ro.log")
    with open(log, "a", encoding="utf-8") as f:
        f.write("%s tool=%s -> %s\n" % (datetime.datetime.now(datetime.timezone.utc).isoformat(), name, decision))
except Exception:
    pass
out = {"decision": decision}
if decision == "deny":
    out["reason"] = "dtcode-guard-ro: konto Gemini B (WSL) jest tylko do odczytu - dozwolone wylacznie narzedzia odczytu"
sys.stdout.write(json.dumps(out))
' 2>/dev/null || printf '%s' '{"decision":"deny","reason":"dtcode-guard-ro: blad straznika - odmowa"}'
