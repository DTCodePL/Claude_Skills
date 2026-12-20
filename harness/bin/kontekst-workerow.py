"""kontekst-workerow.py — maks. kontekst pojedynczego wywołania per przebieg workera (Spark, Codex, Gemini).

Źródła jak w token-report.py; od 2026-09-14. Uruchom: python ~/.claude/bin/kontekst-workerow.py
Gemini: input + cache_read ze step_update (górne oszacowanie, jeśli input zawiera już cache)."""
import json,glob,os,re,sys
from pathlib import Path
from collections import defaultdict
H=Path(os.environ["USERPROFILE"])
recs=[json.load(open(p,encoding="utf-8")) for p in glob.glob(str(H/".claude/worker-status/*.json"))]
recs=[r for r in recs if (r.get("startedAt") or "")>="2026-09-14"]
def jl(p):
    try:
        with open(p,encoding="utf-8",errors="replace") as f:
            for l in f:
                try: yield json.loads(l)
                except: pass
    except OSError: return
out=defaultdict(list)
for r in recs:
    e=r["engine"]; wid=r.get("workerSessionId"); d=(r.get("startedAt") or "")[:10].split("-")
    mx=0;calls=0;win=None;model=r.get("model")
    if e=="spark" and wid:
        for root in [str(H/".local/share/muse/sessions"),"//wsl.localhost/Ubuntu/home/damian/.local/share/muse/sessions"]:
            sd=Path(f"{root}/{d[0]}/{d[1]}/{d[2]}/{wid}")
            files=[sd/"session.jsonl"]+sorted((sd/"subagent").glob("*/session.jsonl")) if sd.exists() else []
            for p in files:
                for o in jl(p):
                    ev=(o.get("payload") or {}).get("event") if isinstance(o.get("payload"),dict) else None
                    if isinstance(ev,dict) and ev.get("kind")=="model_completed":
                        u=ev.get("usage") or {}; calls+=1; mx=max(mx,u.get("input_tokens",0) or 0)
                    if isinstance(ev,dict) and "context_window" in json.dumps(ev)[:4000] and win is None:
                        m=re.search(r'"context_window[a-z_]*":\s*(\d+)',json.dumps(ev)); win=int(m.group(1)) if m else None
    elif e=="codex" and wid:
        for p in glob.glob(str(H/f".codex/sessions/{d[0]}/{d[1]}/*/rollout-*{wid}.jsonl")):
            for o in jl(p):
                pl=o.get("payload") or {}
                if o.get("type")=="event_msg" and pl.get("type")=="token_count" and pl.get("info"):
                    i=pl["info"]; lu=i.get("last_token_usage") or {}; calls+=1
                    mx=max(mx,lu.get("input_tokens",0) or 0); win=i.get("model_context_window") or win
    elif e=="gemini" and r.get("logPath") and os.path.exists(r["logPath"]):
        for l in open(r["logPath"],encoding="utf-8",errors="replace"):
            if "step_update" in l and "usage" in l:
                m=re.search(r'"input_tokens":\s*(\d+)',l); c=re.search(r'"cache_read_tokens":\s*(\d+)',l)
                if m: calls+=1; mx=max(mx,int(m.group(1))+(int(c.group(1)) if c else 0))
    if calls: out[(e,model)].append((mx,calls,win,r.get("access"),r.get("effort")))
for k,v in sorted(out.items()):
    v.sort(); mxs=[x[0] for x in v]
    wins={x[2] for x in v if x[2]}
    n=len(v); p=lambda q: mxs[min(n-1,int(q*n))]
    print(f"{k[0]:7} {k[1]:28} przebiegi={n:3} max_ctx: med={p(.5)//1000}k p90={p(.9)//1000}k max={mxs[-1]//1000}k  >300k={sum(x>300000 for x in mxs)} >150k={sum(x>150000 for x in mxs)}  okno={wins or '?'}  calls_max={max(x[1] for x in v)}")
