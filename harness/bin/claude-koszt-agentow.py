import json,glob,os,sys,datetime as dt
from collections import defaultdict
root=os.path.expanduser("~/.claude/projects")
# $/1M: input, output, cache_read ; write5m=1.25*in, write1h=2*in
P={"opus":(4,20,0.20),"sonnet":(2,10,0.20),"haiku":(0.10,0.50,0.01),"fable":(10,50,1.0)}
def fam(m):
    m=(m or "").lower()
    for k in P:
        if k in m: return k
    return None
W=[("tydz 25.10-01.11",dt.datetime(2026,10,25,3,tzinfo=dt.timezone.utc),dt.datetime(2026,11,1,3,tzinfo=dt.timezone.utc)),
   ("tydz 01.11-teraz",dt.datetime(2026,11,1,3,tzinfo=dt.timezone.utc),dt.datetime(2026,11,9,tzinfo=dt.timezone.utc))]
def cost_of(path, seen):
    tot=defaultdict(float); first=None; ctxmax=0; calls=0
    for line in open(path,encoding="utf-8",errors="ignore"):
        if '"usage"' not in line: continue
        try: e=json.loads(line)
        except: continue
        if e.get("type")!="assistant": continue
        msg=e.get("message") or {}; u=msg.get("usage") or {}
        mid=msg.get("id") or e.get("requestId")
        if not mid or mid in seen: continue
        seen.add(mid)
        f=fam(msg.get("model"))
        if not f: continue
        t=dt.datetime.fromisoformat(e["timestamp"].replace("Z","+00:00"))
        pi,po,pc=P[f]
        cc=u.get("cache_creation") or {}
        w5=cc.get("ephemeral_5m_input_tokens"); w1=cc.get("ephemeral_1h_input_tokens")
        if w5 is None and w1 is None: w5=u.get("cache_creation_input_tokens",0) or 0; w1=0
        c=((u.get("input_tokens",0) or 0)*pi+(w5 or 0)*pi*1.25+(w1 or 0)*pi*2+(u.get("cache_read_input_tokens",0) or 0)*pc+(u.get("output_tokens",0) or 0)*po)/1e6
        ctx=(u.get("input_tokens",0) or 0)+(u.get("cache_read_input_tokens",0) or 0)+(u.get("cache_creation_input_tokens",0) or 0)
        ctxmax=max(ctxmax,ctx); calls+=1
        for name,a,b in W:
            if a<=t<b: tot[name]+=c
        first=first or t
    return tot,first,ctxmax,calls
agg=defaultdict(lambda: defaultdict(float)); runs=defaultdict(list)
seen=set()
# subagents first (so their message ids are not double-counted from sidechain lines)
for meta in glob.glob(root+"/*/*/subagents/*.meta.json"):
    jl=meta[:-len(".meta.json")]+".jsonl"
    if not os.path.exists(jl) or os.path.getmtime(jl)<dt.datetime(2026,10,25).timestamp(): continue
    try: at=json.load(open(meta,encoding="utf-8")).get("agentType") or "?"
    except: at="?"
    tot,first,ctxmax,calls=cost_of(jl,seen)
    for k,v in tot.items(): agg[at][k]+=v
    if sum(tot.values())>0: runs[at].append((first,sum(tot.values()),ctxmax,calls,meta))
# subagent jsonl without meta
for jl in glob.glob(root+"/*/*/subagents/*.jsonl"):
    if os.path.exists(jl[:-6]+".meta.json") or os.path.getmtime(jl)<dt.datetime(2026,10,25).timestamp(): continue
    tot,_,_,_=cost_of(jl,seen)
    for k,v in tot.items(): agg["(subagent bez meta)"][k]+=v
for jl in glob.glob(root+"/*/*.jsonl"):
    if os.path.getmtime(jl)<dt.datetime(2026,10,25).timestamp(): continue
    tot,_,_,_=cost_of(jl,seen)
    for k,v in tot.items(): agg["SESJE GLOWNE"][k]+=v
for name,_,_ in W:
    T=sum(agg[a][name] for a in agg)
    print(f"\n== {name}: razem ${T:,.0f}")
    for a in sorted(agg,key=lambda a:-agg[a][name]):
        v=agg[a][name]
        if v<1: continue
        print(f"  {a:28} ${v:8,.0f}  {100*v/T:5.1f} %")
print("\n== przebiegi wykonawca-opus / wykonawca-sonnet-xhigh / wykonawca (od 25.10)")
for at in ("wykonawca-opus","wykonawca-sonnet-xhigh","wykonawca","koordynator-fali","tester"):
    r=sorted(runs.get(at,[]))
    if not r: print(f"  {at}: 0"); continue
    cs=sorted(x[1] for x in r)
    print(f"  {at}: n={len(r)}  srednio ${sum(cs)/len(cs):.0f}  mediana ${cs[len(cs)//2]:.0f}  max ${cs[-1]:.0f}  sr. wywolan {sum(x[3] for x in r)/len(r):.0f}  sr. max kontekstu {sum(x[2] for x in r)/len(r)/1000:.0f}k")
json.dump({at:[(x[0].isoformat(),x[1],x[2],x[3],x[4]) for x in sorted(v)] for at,v in runs.items() if at.startswith("wykonawca-opus")},open(os.path.join(os.path.dirname(sys.argv[0]),"opus-runs.json"),"w"),default=str)
