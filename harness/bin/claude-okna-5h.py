# Koszt puli Claude'a w oknach 5 h z transkryptow Claude Code (ceny API jako przyblizenie wag abonamentu).
# Uzycie: python claude-okna-5h.py <dni>. Wyniki zmian routingu z 2026-09-28 - pamiec pomiar-zuzycia-claude-2026-09-28.
import json, os, sys, glob, re
from datetime import datetime, timedelta, timezone
from collections import defaultdict

ROOT = os.path.expanduser(r"~\.claude\projects")
DAYS = int(sys.argv[1]) if len(sys.argv) > 1 else 10
SINCE = datetime.now(timezone.utc) - timedelta(days=DAYS)

# $/MTok: input, output, cache read, cache write 5m, cache write 1h
PRICES = {
    "opus-5-6": (4, 20, 0.20, 5, 8),
    "opus-5-5": (4, 20, 0.20, 5, 8),
    "opus-5": (5, 25, 0.50, 6.25, 10),
    "opus-4-7": (5, 25, 0.50, 6.25, 10),
    "sonnet-5-6": (2, 10, 0.10, 2.5, 4),
    "sonnet-5-5": (2, 10, 0.10, 2.5, 4),
    "sonnet-5": (2, 10, 0.20, 2.5, 4),
    "haiku-4-5": (1, 5, 0.10, 1.25, 2),
    "haiku-5-5": (0.10, 0.50, 0.01, 0.125, 0.20),
    "fable-5-1": (10, 50, 0.25, 12.5, 20),
}
# Cena zalezna od dlugosci promptu: (prog tokenow promptu, mnoznik powyzej progu).
# Haiku 5.5: $0,10/$0,50 do 100 tys. promptu, $0,50/$2,50 powyzej (cennik API 2026-10-06).
LONG_PROMPT = {"haiku-5-5": (100_000, 5)}

def price_key(model):
    for k in sorted(PRICES, key=len, reverse=True):
        if k in model:
            return k
    return None

records = {}  # (file, msg_id) -> rec
limits = []
unknown_models = defaultdict(int)

def parse_ts(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00"))

for proj in os.listdir(ROOT):
    pdir = os.path.join(ROOT, proj)
    if not os.path.isdir(pdir):
        continue
    for f in glob.glob(os.path.join(pdir, "**", "*.jsonl"), recursive=True):
        if datetime.fromtimestamp(os.path.getmtime(f), timezone.utc) < SINCE:
            continue
        is_sub = os.sep + "subagents" + os.sep in f
        agent = "SESJA"
        if is_sub:
            meta = f[:-6] + ".meta.json"
            try:
                agent = json.load(open(meta, encoding="utf-8")).get("agentType", "?")
            except Exception:
                agent = "?"
            if os.path.basename(f).startswith("agent-acompact"):
                agent = "compact"
        with open(f, encoding="utf-8", errors="replace") as fh:
            for line in fh:
                if '"assistant"' not in line:
                    continue
                try:
                    o = json.loads(line)
                except Exception:
                    continue
                if o.get("type") != "assistant":
                    continue
                m = o.get("message") or {}
                ts = o.get("timestamp")
                if not ts:
                    continue
                t = parse_ts(ts)
                if t < SINCE:
                    continue
                model = m.get("model", "")
                if model == "<synthetic>" or o.get("isApiErrorMessage"):
                    txt = " ".join(c.get("text", "") for c in (m.get("content") or []) if isinstance(c, dict))
                    if re.search(r"limit", txt, re.I):
                        limits.append((t, proj, txt[:140]))
                    continue
                u = m.get("usage")
                if not u:
                    continue
                pk = price_key(model)
                if not pk:
                    unknown_models[model] += 1
                    continue
                cc = u.get("cache_creation") or {}
                w5 = cc.get("ephemeral_5m_input_tokens", 0) or 0
                w1 = cc.get("ephemeral_1h_input_tokens", 0) or 0
                wtot = u.get("cache_creation_input_tokens", 0) or 0
                if w5 + w1 == 0 and wtot:
                    w5 = wtot
                key = (f, m.get("id") or o.get("requestId") or o.get("uuid"))
                rec = dict(t=t, proj=proj, agent=agent, model=pk, sid=o.get("sessionId"),
                           inp=u.get("input_tokens", 0) or 0, out=u.get("output_tokens", 0) or 0,
                           cr=u.get("cache_read_input_tokens", 0) or 0, w5=w5, w1=w1,
                           speed=u.get("speed"))
                prev = records.get(key)
                if prev is None or rec["out"] >= prev["out"]:
                    records[key] = rec

def cost(r):
    p = PRICES[r["model"]]
    mult = 2 if r.get("speed") == "fast" else 1
    limit, factor = LONG_PROMPT.get(r["model"], (None, 1))
    if limit and r["inp"] + r["cr"] + r["w5"] + r["w1"] > limit:
        mult *= factor
    parts = dict(inp=r["inp"] * p[0], out=r["out"] * p[1], cr=r["cr"] * p[2], w5=r["w5"] * p[3], w1=r["w1"] * p[4])
    return {k: v * mult / 1e6 for k, v in parts.items()}

recs = sorted(records.values(), key=lambda r: r["t"])
for r in recs:
    r["c"] = cost(r)
    r["ct"] = sum(r["c"].values())

# reconstruct 5h windows: a window opens at the first request outside the previous window
windows = []
for r in recs:
    if not windows or r["t"] >= windows[-1]["start"] + timedelta(hours=5):
        windows.append(dict(start=r["t"], recs=[]))
    windows[-1]["recs"].append(r)

limits.sort()
def fmt(t):
    return t.astimezone().strftime("%m-%d %H:%M")

print(f"Rekordy: {len(recs)}, okna 5h: {len(windows)}, komunikaty limitu: {len(limits)}")
if unknown_models:
    print("Nieznane modele:", dict(unknown_models))
print("\n== Komunikaty o limicie ==")
for t, p, txt in limits:
    print(fmt(t), p, "|", txt.replace("\n", " "))

def breakdown(rs):
    by = defaultdict(float)
    for r in rs:
        lab = r["agent"] if r["agent"] != "SESJA" else "SESJA/" + r["model"]
        by[lab] += r["ct"]
    return by

print("\n== Okna 5h (koszt API-równoważny, $) ==")
for w in windows:
    rs = w["recs"]
    tot = sum(r["ct"] for r in rs)
    end = w["start"] + timedelta(hours=5)
    lim = [l for l in limits if w["start"] <= l[0] < end]
    last = rs[-1]["t"]
    tag = f" LIMIT@{fmt(lim[0][0])} (po {(lim[0][0]-w['start']).total_seconds()/3600:.1f} h)" if lim else ""
    if tot < 1:
        continue
    by = breakdown(rs)
    top = ", ".join(f"{k} {v:.0f}" for k, v in sorted(by.items(), key=lambda x: -x[1])[:6])
    opus = sum(r["ct"] for r in rs if "opus" in r["model"])
    print(f"{fmt(w['start'])} - {fmt(last)}  suma {tot:6.1f}  OPUS {opus:6.1f} ({100*opus/tot:3.0f}%)  reszta {tot-opus:6.1f}{tag}")

print("\n== Cały okres: udział wg linii ==")
tot = sum(r["ct"] for r in recs)
by = breakdown(recs)
for k, v in sorted(by.items(), key=lambda x: -x[1]):
    n = len({(r['sid'], r['agent']) for r in recs if (r['agent'] if r['agent'] != 'SESJA' else 'SESJA/' + r['model']) == k})
    print(f"{k:28s} {v:8.1f} $  {100*v/tot:5.1f} %")
print(f"{'RAZEM':28s} {tot:8.1f} $")

print("\n== Składowe kosztu wg linii (%) ==")
comp = defaultdict(lambda: defaultdict(float))
tok = defaultdict(lambda: defaultdict(int))
for r in recs:
    lab = r["agent"] if r["agent"] != "SESJA" else "SESJA/" + r["model"]
    for k, v in r["c"].items():
        comp[lab][k] += v
    for k in ("inp", "out", "cr", "w5", "w1"):
        tok[lab][k] += r[k]
    tok[lab]["n"] += 1
for lab, c in sorted(comp.items(), key=lambda x: -sum(x[1].values())):
    s = sum(c.values())
    if s < 1:
        continue
    t = tok[lab]
    print(f"{lab:28s} out {100*c['out']/s:4.0f}% | cache read {100*c['cr']/s:4.0f}% | cache write5m {100*c['w5']/s:4.0f}% 1h {100*c['w1']/s:4.0f}% | input {100*c['inp']/s:3.0f}%"
          f"  || wywołań {t['n']}, śr. kontekst {(t['cr']+t['w5']+t['w1']+t['inp'])/max(t['n'],1)/1000:.0f}k, śr. out {t['out']/max(t['n'],1):.0f}")

json.dump([dict(t=r["t"].isoformat(), proj=r["proj"], agent=r["agent"], model=r["model"], sid=r["sid"], ct=r["ct"], **{k: r[k] for k in ("inp","out","cr","w5","w1")}) for r in recs],
          open(os.path.join(os.path.expanduser(r"~\.claude\limity"), "okna-rekordy.json"), "w"))
