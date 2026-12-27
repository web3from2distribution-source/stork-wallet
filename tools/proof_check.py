import json
from pathlib import Path
import re
import sys


ROOT = Path(__file__).resolve().parents[1]
ERRORS = []


def read(relative):
    path = ROOT / relative
    if not path.is_file():
        ERRORS.append(f"missing {relative}")
        return ""
    return path.read_text()


def require(condition, message):
    if not condition:
        ERRORS.append(message)


index = read("index.html")
readme = read("README.md")
security = read("SECURITY_RULINGS.md")
truth_text = read("DEPLOYED_TRUTH.json")
current_rulings = read("docs/RULINGS-78A-80.md")
pricing_rulings = read("RULINGS-65C-77A.md")
contract_prep = read("CONTRACT_PREP.md")
readiness = read("DEPLOYMENT_READINESS.md")
manifest_text = read("PACK_MANIFEST.json")

try:
    truth = json.loads(truth_text)
    manifest = json.loads(manifest_text)
except json.JSONDecodeError as exc:
    truth = {}
    manifest = {}
    ERRORS.append(f"invalid JSON: {exc}")

require(truth.get("status") == "NOT_DEPLOYED", "deployment truth must remain NOT_DEPLOYED")
require(truth.get("deployable") is False, "deployment truth must explicitly disallow deployment")
require(truth.get("release") == "NOT_AUTHORIZED", "release must not be authorized")
require(truth.get("verification") == "NOT_SUBMITTED", "verification must not be submitted")
require(truth.get("audit") == "NOT_AUDITED", "audit must not be claimed")
require(truth.get("exactMatch") == "PENDING_AUTHORITATIVE_SOURCES_AND_ARTIFACTS", "exact-match must remain pending")
require(truth.get("chainId") is None, "chain id must remain unset")
require(all(value is None for value in truth.get("addresses", {}).values()), "deployment addresses must remain unset")
require(truth.get("sourceCommit") is None and truth.get("compilerSettings") is None, "release build inputs must remain unset")
require(truth.get("runtimeHashes") is None, "runtime hashes must remain unset")
require(manifest.get("status") == "BLOCKED", "pack manifest must say BLOCKED until inputs exist")

for label, text in (
    ("index.html", index),
    ("README.md", readme),
    ("SECURITY_RULINGS.md", security),
    ("RULINGS-65C-77A.md", pricing_rulings),
    ("DEPLOYMENT_READINESS.md", readiness),
):
    require("$0.45/GB/year" in text, f"{label} missing current storage rate")
    require("round up" in text.lower() and "mb" in text.lower(), f"{label} missing MB rounding term")
    require("$0.01 minimum" in text, f"{label} missing minimum")
    require("no refund" in text.lower(), f"{label} missing no-refund term")
    require("tax included" in text.lower(), f"{label} missing tax term")
    require("renewal prospective" in text.lower(), f"{label} missing renewal term")

require(all(term in current_rulings for term in ("78A", "80", "Hezuendama", "NOT_DEPLOYED")), "current rulings record incomplete")
require("24,576" in contract_prep and "excludes" in contract_prep, "split-deployer size-check gap must be documented")

for stale in (
    "0x4a33F5ed8eB1B6A3c135b3d280D06163aa6F0e57",
    "0xfB8aeEa8Da5B648f474736c8ceDC899fe28625F1",
    "0x0000000071727De22E5E9d8BAf0edAc6f37da032",
    "0x3c499c542cEF5E3811e1192ce70d8cC03d5c3359",
    "0x118F",
    "0x9D8f",
    "polygon-bor-rpc.publicnode.com",
    "polygon.drpc.org",
    "rpc-mainnet.matic.quiknode.pro",
):
    require(stale.lower() not in index.lower(), f"stale network/deployment anchor remains in UI: {stale}")

require('var DEPLOYMENT_STATUS = "NOT_DEPLOYED"' in index, "UI deployment status must fail closed")
require("var RPCS = []" in index, "UI must not configure live RPC defaults")
require("NOT_DEPLOYED: on-chain reads are disabled" in index, "RPC reads must fail closed")
require(index.index('function submitUserOp(') < index.index("NOT_DEPLOYED: signing and UserOperation submission are disabled.") < index.index("wotsSign(info.signing.sk, hash)"), "UserOperation signing guard must precede WOTS signing")
require("NOT_DEPLOYED: transactions and gas spending are disabled." in index, "generic transaction path must fail closed")
require("NOT_DEPLOYED: opening a vault is disabled" in index, "vault opening must fail closed")
require("Distinct second hardware key accepted." not in index, "text equality must not be presented as hardware attestation")
require("function sCheck" not in index and "function sAdd" not in index, "fake trust-anchor/queue stubs remain in UI")
require(re.search(r"</body>\s*</html>\s*$", index) is not None, "HTML document must close cleanly")

if ERRORS:
    print("FAIL: " + "; ".join(ERRORS))
    sys.exit(1)
print("stork proof_check: PASS (NOT_DEPLOYED gates consistent; packs remain blocked)")
