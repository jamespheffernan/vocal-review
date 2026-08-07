import os, sys, json, urllib.request, time

key = os.environ["OPENROUTER_API_KEY"]
sysf, msgf, temp, modelsf = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
schemaf = sys.argv[5] if len(sys.argv) > 5 else None
system = open(sysf).read()
msg = open(msgf).read()
models = [l.strip() for l in open(modelsf) if l.strip() and not l.startswith("#")]
schema = json.load(open(schemaf)) if schemaf else None

for m in models:
    payload = {
        "model": m,
        "messages": [
            {"role": "system", "content": system},
            {"role": "user", "content": msg},
        ],
        "temperature": float(temp),
    }
    if schema:
        payload["response_format"] = {"type": "json_schema",
                                      "json_schema": {"name": "edits", "strict": True, "schema": schema}}
    req = urllib.request.Request(
        "https://openrouter.ai/api/v1/chat/completions",
        data=json.dumps(payload).encode(),
        headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"},
    )
    print("\n================ " + m + " ================")
    try:
        t0 = time.time()
        r = json.load(urllib.request.urlopen(req, timeout=240))
        dt = time.time() - t0
        if "choices" not in r:
            print("NO CHOICES: " + json.dumps(r)[:300]); continue
        mo = r["choices"][0]["message"]
        content = mo.get("content", "") or ""
        u = r.get("usage", {})
        print(content.strip() if content.strip() else "(empty; msg=" + json.dumps(mo)[:300] + ")")
        print(f"\n[[{dt:.1f}s | in {u.get('prompt_tokens','?')} out {u.get('completion_tokens','?')}]]")
    except urllib.error.HTTPError as e:
        print(f"HTTP {e.code}: {e.read().decode()[:250]}")
    except Exception as e:
        print(f"ERROR: {type(e).__name__}: {e}")
