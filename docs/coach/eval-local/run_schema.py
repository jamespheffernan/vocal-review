import sys, json, urllib.request, time
model, sysf, msgf, schemaf = sys.argv[1:5]
payload = {"model":model,"messages":[{"role":"system","content":open(sysf).read()},{"role":"user","content":open(msgf).read()}],"stream":False,"think":False,"format":json.load(open(schemaf)),"options":{"temperature":0.2}}
req=urllib.request.Request("http://localhost:11434/api/chat",data=json.dumps(payload).encode(),headers={"Content-Type":"application/json"})
t0=time.time(); resp=json.load(urllib.request.urlopen(req,timeout=600)); dt=time.time()-t0
print(resp.get("message",{}).get("content","")); ec=resp.get("eval_count",0); ed=resp.get("eval_duration",0)
print(f"\n[[{model} | schema-constrained | {dt:.1f}s | {ec} tok | {ec/(ed/1e9) if ed else 0:.0f} tok/s]]")
