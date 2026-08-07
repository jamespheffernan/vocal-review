import sys, json, urllib.request, time

model, sysf, msgf = sys.argv[1], sys.argv[2], sys.argv[3]
think = (len(sys.argv) > 4 and sys.argv[4].lower() == "true")
system = open(sysf).read()
msg = open(msgf).read()
payload = {
    "model": model,
    "messages": [
        {"role": "system", "content": system},
        {"role": "user", "content": msg},
    ],
    "stream": False,
    "think": think,
    "options": {"temperature": 0.7},
}
req = urllib.request.Request(
    "http://localhost:11434/api/chat",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json"},
)
t0 = time.time()
resp = json.load(urllib.request.urlopen(req, timeout=600))
dt = time.time() - t0
content = (resp.get("message", {}) or {}).get("content", "")
ec = resp.get("eval_count", 0) or 0
ed = resp.get("eval_duration", 0) or 0
tps = (ec / (ed / 1e9)) if ed else 0
print(content.strip())
print(f"\n[[{model} | think={think} | {dt:.1f}s wall | {ec} tok | {tps:.0f} tok/s]]")
