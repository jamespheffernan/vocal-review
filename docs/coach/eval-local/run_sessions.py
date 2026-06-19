import os, sys, json, urllib.request, time

key = os.environ["OPENROUTER_API_KEY"]
sysf, modelsf, outf = sys.argv[1], sys.argv[2], sys.argv[3]
system = open(sysf).read()
models = [l.strip() for l in open(modelsf) if l.strip() and not l.startswith("#")]

HDR = ('Today is Sunday 14 June 2026. Known tags: @Computer, @Phone, @Turf-Review, '
       '@iPad, @Career, @Manon, @FM26, @FM-Save, @Obsidian, @Waiting.\n\n')
P1 = '{"name":"FM26 Deepener tactics guide and save checks","status":"active","actions":[{"text":"Refresh tactics.turfterrace.com tunnel proof","tag":"@Computer","completed":true},{"text":"Filter decoded corpus for mid-block examples","tag":"@Computer","completed":false},{"text":"Trace suspicious ledger row back to source artifact","tag":"@FM-Save","flag":true,"completed":false}],"obsidian":{"purpose":"Use decoded FM26 material to make better tactical guidance without polluting live-save advice.","freeform":"Jun 14 - suspicious ledger rows need source tracing before they change football guidance."}}'
P2 = '{"name":"Career Development daily sourcer strong packet","status":"active","actions":[{"text":"Run James daily sourcer with since-last-successful scan","tag":"@Computer","completed":true},{"text":"Publish strong packet to Turf Review","tag":"@Computer","completed":false},{"text":"Capture side-door outreach angles for the strongest roles","tag":"@Computer","completed":false}],"obsidian":{"purpose":"Keep the search anchored on the saved founder/CEO-proximate AI transformation thesis.","freeform":"Jun 14 - report digest path, backlog path, strong counts, and Turf Review URL after each run."}}'
P3 = '{"name":"Vocal Review installed-app trust repair","status":"active","goal":"Make the weekly review assistant trustworthy against the installed app, not only the repo","last_activity":"2026-06-13","deferred_count":1,"actions":[{"text":"Reinstall /Applications/Vocal Review.app from the current build","tag":"@Computer","completed":true},{"text":"Verify installed app gets the first coach reply","tag":"@Computer","flag":true,"completed":false},{"text":"Run focused ReviewEngineTests for commit-gate recovery","tag":"@Computer","completed":false}],"obsidian":{"purpose":"Repair trust after the app missed the first coach reply and staged-write feedback felt invisible.","freeform":"Jun 14 - acceptance boundary is the installed app producing the first real coach reply plus focused engine proof."}}'

TURNS = [
 {"label":"Project 1 · FM26 Deepener tactics guide and save checks (healthy)","say":"",
  "inject":HDR+"Current project (JSON):\n"+P1+"\n\nOpen the conversation for this project."},
 {"label":"reply","say":"Yes, the tunnel proof is refreshed this morning.","inject":""},
 {"label":"advance -> Project 2 · Career Development daily sourcer strong packet (active)","say":"Good, move on to the next one.",
  "inject":"Current project (JSON):\n"+P2+"\n\nOpen this project."},
 {"label":"multi-edit (3 ops, cross-project)","say":"Actually the packet is published now, so tick that off. Next thing is capture the side-door outreach angles for the top two roles - put it on Computer, due Friday. And add a task to Manon daily sourcer fit calibration to review the flagged backlog.","inject":""},
 {"label":"confirm + advance -> Project 3 · Vocal Review installed-app trust repair (stalled)","say":"Yep, that's right. Next.",
  "inject":"Current project (JSON):\n"+P3+"\n\nOpen this project."},
 {"label":"answers the probe","say":"I'm worried we'll say it works because tests pass and then the app still won't answer.","inject":""},
 {"label":"takes the tiny step","say":"Yeah, make the tiny step opening the installed app and proving the first reply.","inject":""},
 {"label":"ends the review","say":"That's me done for today.","inject":""},
]

def call(model, messages):
    payload={"model":model,"messages":messages,"temperature":0.4}
    req=urllib.request.Request("https://openrouter.ai/api/v1/chat/completions",
        data=json.dumps(payload).encode(),
        headers={"Authorization":"Bearer "+key,"Content-Type":"application/json"})
    r=json.load(urllib.request.urlopen(req,timeout=180))
    return (r["choices"][0]["message"].get("content","") or "").strip()

alls=[]
for m in models:
    print("\n########### "+m+" ###########")
    messages=[{"role":"system","content":system}]; tr=[]
    for t in TURNS:
        uc=(t["inject"]+("\n\nThe user says: \""+t["say"]+"\"" if t["say"] else "")).strip()
        messages.append({"role":"user","content":uc})
        try:
            a=call(m,messages)
        except Exception as e:
            a="[ERROR: %s]"%type(e).__name__
        messages.append({"role":"assistant","content":a})
        tr.append({"label":t["label"],"say":t["say"],"ctx":bool(t["inject"]),"coach":a})
        ulabel=t["say"] if t["say"] else "["+t["label"]+"]"
        print("  U: "+ulabel)
        print("  C: "+a.replace("\n"," / ")[:380])
    alls.append({"model":m,"transcript":tr})
json.dump(alls, open(outf,"w"), ensure_ascii=False)
print("\nWROTE "+outf+" ("+str(len(alls))+" sessions)")
