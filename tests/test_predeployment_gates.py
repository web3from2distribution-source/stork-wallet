import json
from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
INDEX = (ROOT / "index.html").read_text()
TRUTH = json.loads((ROOT / "DEPLOYED_TRUTH.json").read_text())


class DeploymentGateTests(unittest.TestCase):
    def test_truth_has_no_deployment_anchors(self):
        self.assertEqual(TRUTH["status"], "NOT_DEPLOYED")
        self.assertFalse(TRUTH["deployable"])
        self.assertTrue(all(value is None for value in TRUTH["addresses"].values()))
        self.assertIsNone(TRUTH["chainId"])
        self.assertEqual(TRUTH["release"], "NOT_AUTHORIZED")

    def test_ui_has_no_live_chain_default_or_historical_addresses(self):
        self.assertIn("var RPCS = []", INDEX)
        self.assertIn('var DEPLOYMENT_STATUS = "NOT_DEPLOYED"', INDEX)
        self.assertNotIn("https://", INDEX)
        self.assertNotIn("fetch(", INDEX)
        for address in (
            "0x4a33F5ed8eB1B6A3c135b3d280D06163aa6F0e57",
            "0xfB8aeEa8Da5B648f474736c8ceDC899fe28625F1",
            "0x0000000071727De22E5E9d8BAf0edAc6f37da032",
            "polygon-bor-rpc.publicnode.com",
            "polygon.drpc.org",
        ):
            self.assertNotIn(address.lower(), INDEX.lower())

    def test_every_write_and_sign_path_is_gated(self):
        tx_guard = "NOT_DEPLOYED: transactions and gas spending are disabled."
        tx_call = 'method: "eth_sendTransaction"'
        self.assertLess(INDEX.index(tx_guard), INDEX.index(tx_call))
        sign_guard = "NOT_DEPLOYED: signing and UserOperation submission are disabled."
        sign_call = "wotsSign(info.signing.sk, hash)"
        self.assertLess(INDEX.index(sign_guard), INDEX.index(sign_call))
        self.assertLess(INDEX.index("NOT_DEPLOYED: on-chain reads are disabled"), INDEX.index("function runAll("))
        self.assertIn("NOT_DEPLOYED: deployment addresses and exact-match artifacts are unavailable", INDEX)

    def test_trust_anchor_text_is_not_passed_off_as_attestation(self):
        self.assertNotIn("Distinct second hardware key accepted.", INDEX)
        self.assertNotIn("function sCheck", INDEX)
        self.assertIn("Comparing user-entered labels is not identity proof.", INDEX)
        self.assertIn("No authenticity claim is made.", INDEX)

    def test_current_pricing_is_consistent_and_old_monthly_rate_is_absent(self):
        targets = [
            ROOT / "README.md",
            ROOT / "SECURITY_RULINGS.md",
            ROOT / "RULINGS-65C-77A.md",
            ROOT / "DEPLOYMENT_READINESS.md",
            ROOT / "index.html",
        ]
        for target in targets:
            text = target.read_text().lower()
            self.assertIn("$0.45/gb/year", text, target.name)
            self.assertIn("round up", text, target.name)
            self.assertIn("$0.01 minimum", text, target.name)
            self.assertIn("no refund", text, target.name)
            self.assertIn("tax included", text, target.name)
            self.assertIn("renewal prospective", text, target.name)
            self.assertIsNone(re.search(r"\$?0\.15\s*/\s*gb\s*/\s*(?:month|mo)", text), target.name)
            self.assertIsNone(re.search(r"\$?1\.80\b", text), target.name)

    def test_archive_packs_are_not_claimed_verified(self):
        manifest = json.loads((ROOT / "PACK_MANIFEST.json").read_text())
        self.assertEqual(manifest["status"], "BLOCKED")
        self.assertIsNone(manifest["sourceHashes"])
        self.assertIsNone(manifest["bytecodeHashes"])


if __name__ == "__main__":
    unittest.main()
