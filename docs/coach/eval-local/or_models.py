import os, json, urllib.request

key = os.environ["OPENROUTER_API_KEY"]
req = urllib.request.Request(
    "https://openrouter.ai/api/v1/models",
    headers={"Authorization": "Bearer " + key},
)
data = json.load(urllib.request.urlopen(req, timeout=60))["data"]

# keywords for "lower-cost, relevant" candidates
kw = ["haiku", "gemini-2.5-flash", "gemini-3", "gemini-2.0-flash", "flash-lite",
      "gpt-5", "o4-mini", "gpt-4.1-mini", "deepseek", "qwen3", "qwen-3",
      "mistral-small", "ministral", "llama-3.3", "llama-4", "glm-4", "glm-5",
      "grok-4", "grok-3-mini", "nova-lite", "command-r"]

rows = []
for m in data:
    mid = m["id"]
    low = mid.lower()
    if not any(k in low for k in kw):
        continue
    p = m.get("pricing", {})
    pin = float(p.get("prompt", 0) or 0) * 1e6
    pout = float(p.get("completion", 0) or 0) * 1e6
    ctx = m.get("context_length", 0)
    # only keep genuinely low-cost (output <= $3/Mtok)
    if pout > 3.01:
        continue
    rows.append((pout, pin, mid, ctx))

rows.sort()
print(f"{'OUT$/M':>7} {'IN$/M':>7}  {'ctx':>7}  model")
for pout, pin, mid, ctx in rows:
    print(f"{pout:7.3f} {pin:7.3f}  {ctx:7d}  {mid}")
print(f"\n{len(rows)} candidate models (output <= $3/Mtok)")
