import json, glob, os, re, datetime as dt
from collections import defaultdict, Counter

root = os.path.expanduser("~/.claude/projects")
P = {"opus": (4, 20, 0.20), "sonnet": (2, 10, 0.20), "haiku": (0.10, 0.50, 0.01), "fable": (10, 50, 1.0)}


def fam(m):
    m = (m or "").lower()
    for k in P:
        if k in m:
            return k


A = dt.datetime(2026, 10, 25, 3, tzinfo=dt.timezone.utc)


def ts(e):
    return dt.datetime.fromisoformat(e["timestamp"].replace("Z", "+00:00"))


def cat(name, inp):
    if name in ("Bash", "PowerShell"):
        c = (inp or {}).get("command", "")
        if "worker-run.ps1" in c:
            return "sh:start workera"
        if re.search(r"worker-status|\.log\b|Get-Content.*logs", c):
            return "sh:stan/log workera"
        if re.search(r"\bgit\b", c):
            return "sh:git"
        if re.search(r"\b(npm|npx|ng)\b", c):
            return "sh:npm/ng (lint/test/build)"
        if re.search(r"\bdotnet\b", c):
            return "sh:dotnet"
        if re.search(r"\bsqlcmd\b", c):
            return "sh:sql"
        if re.search(r"browser-check|pwcli|playwright", c):
            return "sh:browser-check"
        if re.search(r"\bpython|\.py\b", c):
            return "sh:python"
        if re.search(r"\b(cat|sed|head|tail|grep|rg|find|ls|wc|Select-String|Get-ChildItem|Get-Content)\b", c):
            return "sh:czytanie plikow"
        if re.search(r"sleep|Start-Sleep|Wait-", c):
            return "sh:czekanie"
        return "sh:inne"
    if name.startswith("mcp__"):
        s = name.split("__")[1]
        return "mcp:" + ("ado" if "azure" in s else "figma" if "Figma" in s else "playwright" if "playwright" in s else "qasphere" if "qasphere" in s else s)
    if name == "Read":
        return "Read"
    if name in ("Grep", "Glob"):
        return "Grep/Glob"
    if name in ("Edit", "Write", "NotebookEdit"):
        return "Edit/Write"
    if name in ("Agent", "Task"):
        return "Agent (start subagenta)"
    if name in ("TaskOutput", "TaskStop", "Monitor", "ScheduleWakeup"):
        return "czekanie/odczyt tla"
    return name


def sizeof(c):
    if isinstance(c, str):
        return len(c)
    if isinstance(c, list):
        return sum(len(b.get("text", "")) if isinstance(b, dict) else len(str(b)) for b in c)
    return len(str(c))


G = defaultdict(float); GC = Counter(); GR = Counter(); TT = defaultdict(float); sess = []
split = defaultdict(float); rewrite = [0, 0.0]; ctxs = []
for jl in glob.glob(root + "/*/*.jsonl"):
    if os.path.getmtime(jl) < A.timestamp():
        continue
    ents = []
    for line in open(jl, encoding="utf-8", errors="ignore"):
        try:
            e = json.loads(line)
        except Exception:
            continue
        if e.get("isSidechain") or "timestamp" not in e:
            continue
        if e.get("type") not in ("user", "assistant", "system"):
            continue
        try:
            t = ts(e)
        except Exception:
            continue
        if t < A:
            continue
        ents.append((t, e))
    if not ents:
        continue
    ents.sort(key=lambda x: x[0])
    seen = set(); tu = {}; cost = 0; calls = 0; comp = 0; TS = defaultdict(float); pbis = Counter()
    lastt = None; lastcall = None; pending = {}; msgtools = defaultdict(list)
    for t, e in ents:
        typ = e["type"]; msg = e.get("message") or {}
        if typ == "system" and e.get("subtype") == "compact_boundary":
            comp += 1
        if typ == "assistant":
            mid = msg.get("id")
            for b in msg.get("content") or []:
                if isinstance(b, dict) and b.get("type") == "tool_use":
                    c = cat(b.get("name", ""), b.get("input")); tu[b.get("id")] = c; msgtools[mid].append(c)
                if isinstance(b, dict) and b.get("type") == "text":
                    pbis.update(re.findall(r"#(\d{4})\b", b.get("text", "")))
            u = msg.get("usage") or {}; f = fam(msg.get("model"))
            if mid and mid not in seen and f:
                seen.add(mid); pi, po, pc = P[f]; cc = u.get("cache_creation") or {}
                w5 = cc.get("ephemeral_5m_input_tokens"); w1 = cc.get("ephemeral_1h_input_tokens")
                if w5 is None and w1 is None:
                    w5 = u.get("cache_creation_input_tokens", 0) or 0; w1 = 0
                parts = {
                    "odczyt cache": (u.get("cache_read_input_tokens", 0) or 0) * pc,
                    "zapis cache": ((w5 or 0) * pi * 1.25 + (w1 or 0) * pi * 2),
                    "wejscie": (u.get("input_tokens", 0) or 0) * pi,
                    "wyjscie": (u.get("output_tokens", 0) or 0) * po,
                }
                c = sum(parts.values()) / 1e6; cost += c; calls += 1
                for k, v in parts.items():
                    split[k] += v / 1e6
                ctx = (u.get("cache_read_input_tokens", 0) or 0) + (u.get("cache_creation_input_tokens", 0) or 0) + (u.get("input_tokens", 0) or 0)
                ctxs.append(ctx)
                if lastcall and (t - lastcall).total_seconds() > 300 and (u.get("cache_creation_input_tokens", 0) or 0) > 100000:
                    rewrite[0] += 1; rewrite[1] += parts["zapis cache"] / 1e6
                lastcall = t; pending[mid] = c
        if typ == "user":
            mc = msg.get("content")
            if isinstance(mc, list):
                for b in mc:
                    if isinstance(b, dict) and b.get("type") == "tool_result":
                        GR[tu.get(b.get("tool_use_id"), "?")] += sizeof(b.get("content"))
            elif isinstance(mc, str):
                pbis.update(re.findall(r"#(\d{4})\b", mc))
        if lastt is not None:
            g = (t - lastt).total_seconds()
            if typ == "assistant":
                k = "architekt: generowanie"
            elif typ == "system":
                k = "system/kompakcja"
            else:
                mc = msg.get("content")
                trs = [b for b in mc if isinstance(b, dict) and b.get("type") == "tool_result"] if isinstance(mc, list) else []
                if trs:
                    k = "narzedzie: " + tu.get(trs[0].get("tool_use_id"), "?")
                elif isinstance(mc, str) and "<task-notification" in mc:
                    k = "CZEKANIE na tlo (workerzy/agenci)"
                elif isinstance(mc, str) and mc.startswith("This session is being continued"):
                    k = "system/kompakcja"
                else:
                    k = "UZYTKOWNIK (czas wlasciciela)"
            TS[k] += g; TT[k] += g
        lastt = t
    for mid, c in pending.items():
        tl = msgtools.get(mid) or ["(bez narzedzia: odpowiedz)"]
        for c2 in tl:
            G[c2] += c / len(tl); GC[c2] += 1 / len(tl)
    if cost > 0.5:
        proj = os.path.basename(os.path.dirname(jl)).replace("d--projects-DTCode-", "").replace("D--projects-DTCode-", "")[:14]
        sess.append(dict(cost=cost, calls=calls, comp=comp, TS=TS, pbi=pbis.most_common(2), name=os.path.basename(jl)[:8], proj=proj, start=ents[0][0]))

T = sum(s["cost"] for s in sess)
print(f"SESJE GLOWNE od 25.10: {len(sess)} sesji, ${T:,.0f}, wywolan {sum(s['calls'] for s in sess)}, kompakcji {sum(s['comp'] for s in sess)}")
ctxs.sort()
print(f"kontekst na wywolanie: mediana {ctxs[len(ctxs)//2]/1000:.0f}k, srednia {sum(ctxs)/len(ctxs)/1000:.0f}k, >250k: {100*sum(1 for x in ctxs if x > 250000)/len(ctxs):.0f}% wywolan")
print("podzial kosztu: " + ", ".join(f"{k} {100*v/sum(split.values()):.0f}%" for k, v in sorted(split.items(), key=lambda x: -x[1])))
print(f"ponowny zapis calego kontekstu po przerwie >5 min: {rewrite[0]} razy, ${rewrite[1]:.0f}")
print("\nKOSZT wg narzedzia wywolanego w danym kroku (top 18):")
for k, v in sorted(G.items(), key=lambda x: -x[1])[:18]:
    print(f"  {k:34} ${v:6,.0f} {100*v/T:4.1f}%  krokow {GC[k]:5.0f}  ${v/max(GC[k],1):.2f}/krok")
R = sum(GR.values())
print("\nCO ZAPELNIA KONTEKST (rozmiar wynikow narzedzi, top 12):")
for k, v in GR.most_common(12):
    print(f"  {k:34} {v/1e6:5.1f} M znakow {100*v/R:4.1f}%")
own = sum(v for k, v in TT.items() if not k.startswith("UZYT"))
print(f"\nCZAS (suma po sesjach): bez czasu wlasciciela {own/3600:.0f} h; wlasciciel {TT['UZYTKOWNIK (czas wlasciciela)']/3600:.0f} h")
for k, v in sorted(TT.items(), key=lambda x: -x[1])[:18]:
    if not k.startswith("UZYT"):
        print(f"  {k:44} {v/3600:6.1f} h {100*v/own:4.1f}%")
print("\nTOP 12 sesji:")
for s in sorted(sess, key=lambda s: -s["cost"])[:12]:
    o = sum(v for k, v in s["TS"].items() if not k.startswith("UZYT")) or 1
    w = s["TS"].get("CZEKANIE na tlo (workerzy/agenci)", 0); g = s["TS"].get("architekt: generowanie", 0)
    print(f"  {s['start']:%d.%m} {s['proj']:14} {s['name']} ${s['cost']:5.0f} wyw {s['calls']:4} komp {s['comp']:2} | {o/3600:4.1f} h nasze: gen {100*g/o:3.0f}% czek.tlo {100*w/o:3.0f}% | PBI {s['pbi']}")
