import pathlib, unittest
ROOT = pathlib.Path(__file__).resolve().parents[1]
class LegalCopyGate(unittest.TestCase):
    def test_decided_l1b_l5a_copy(self):
        t = (ROOT / 'docs' / 'LEGAL-TERMS-PRIVACY.md').read_text()
        for s in ['Arshad Khalil Redd', 'sole proprietor', 'personally liable', 'dbprecept.us', 'Governing law and venue are intentionally not chosen', 'counsel-filtered', 'Every operator power, disclosed', 'designed PQ-safe/recoverable, unaudited', 'on-device only', 'explicit consent', 'must not be retained', 'must not be put on-chain', 'minimum data', 'encrypted', 'export and delete rights', 'L6 (DMCA) is held pending the Tim repository/direct ruling', 'uploader is solely liable', 'does not scan', 'valid legal process only', '$0.45/GB/year', 'rounded up to the nearest MB', '$0.01 minimum', 'no refunds', 'Taxes are included', 'Renewal changes are prospective only', 'exact claim only', 'software only', 'no custody', 'no yield', 'no token sale', 'counsel opinion is for later', 'plain source scrutiny', 'ESTP9 is separate', 'Bounded operations', 'withdraw and export remain available']:
            self.assertIn(s, t)
        for bad in ['quantum-proof guarantee', 'guaranteed recovery is promised']:
            self.assertNotIn(bad, t)
if __name__ == '__main__':
    unittest.main()
