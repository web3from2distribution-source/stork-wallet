import json,pathlib,sys
root=pathlib.Path(__file__).resolve().parents[1]
errs=[]
for f in ["index.html","DEPLOYED_TRUTH.json","docs/RULINGS-78A-80.md"]:
    if not (root/f).exists(): errs.append(f"missing {f}")
try:
    truth=json.loads((root/"DEPLOYED_TRUTH.json").read_text())
    if truth.get("status")!="NOT_DEPLOYED": errs.append("DEPLOYED_TRUTH status is not NOT_DEPLOYED")
except Exception as e: errs.append(str(e))
doc=(root/"docs/RULINGS-78A-80.md").read_text() if (root/"docs/RULINGS-78A-80.md").exists() else ""
for s in ["78A","80","Hezuendama","NOT_DEPLOYED"]:
    if s not in doc: errs.append(f"rulings doc missing {s}")
print("FAIL: "+"; ".join(errs) if errs else "stork proof_check: PASS")
sys.exit(1 if errs else 0)
