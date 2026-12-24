# Foundry results — Dec 24, 2026
Forge 1.11.0 (a85487150c), installed workspace-local via foundryup. solc 0.8.24, optimizer 200, Cancun; BAV viaIR.
No deploy/transact/post. Commands: `forge test -vv --gas-report`, `forge build --sizes`, mutants via single-line source edits on copies.

## Stork fixed generation (stork-size src == 7pass src, diff clean)
- As shipped: 8 passed / 4 failed. All 4 = test-harness bugs, not contract bugs:
  cheatcode (prank/expectRevert) consumed by argument-evaluation external calls
  (_pkHash->verifier.pkHashOf, MAX_PERMIT_CAP(), MAX_CREATION_FEE()).
- Harness corrected (arguments hoisted, contracts untouched): **12/12 PASS**.
  Substituted nextPkHash fails, valid rotation+replay fails, cross-wallet replay fails,
  recovery copied-calldata/delay/auto-cancel/expiry, permit ceilings/binding/revoke/expiry,
  factory timelock/cap/renounce/pair+pk-reuse, prefund-no-burn.
- Mutants 3/3 killed: M1 nextPkHash unbound from digest -> testSubstitutedNextPkHashFails FAIL;
  M2 permit cap check removed -> ceilings FAIL; M3 factory fee cap removed -> timelock FAIL.
- Gas (test): validate-path tests 4.1M-8.6M incl. WOTS keygen in-test; verifier verify ~341k-366k,
  pkHashOf 202,775; factory createWallet max 3,006,116.
- No fuzz/invariant tests present in package; adversarial unit tests only. Cap denomination
  (1_000_000 ether raw), ABI restore, roles, audit still open decisions.

## BAV rebuild (rebuild-package-v2; registry == stork-size bav)
- As shipped: 7/8. testTransferZeroesAnchor: canPlay requires profiles[who]; fan recipient
  never profiled (sendCopy does not auto-profile recipient — UX gap to fix or document).
- Harness corrected (registerProfile): **8/8 PASS** incl. artist bulk 100 = $1.00 fees only,
  fan bulk 100x$0.25 = $26.00, direct-hook bypass reverts, plain transfer blocked,
  anchor zeroed on send + re-anchor, batch bounds 10-100, sample once.
- Exact $0.57 added: artist1 $0.01, fan1 $0.58, artist10 $0.10, fan10 $5.80 — PASS.
- bav-1-6 sims rerun: JS seeds 1,7,42,137,2026 pass=35,532 fail=0;
  Python pass=1,600,532 fail=0. Design-logic only, not real Worker/R2/chain.
- bav-crossref-28: docs only, no code to test.

## Compile all 6 (stork-size), sizes match Exodus ledger exactly
WOTSVerifier 1,139; DBPreceptPQWallet 8,144; DBPreceptPermitRegistry 3,485;
StorkWalletFactory 15,942 (margin 8,634); BoltedAudioValueRegistry 10,137;
BoltedCommissionCampaigns 2,264. No EIP-170 breach. Lint warnings only
(reentrancy-events, block-timestamp).

## Verdict
Stork fixed generation PASSES Foundry adversarial suite once test-harness bugs fixed;
corrected test file must ship with repo update (package as-is is 8/12).
Ready-for-upload folder prepared; deploy still gated on ABI/cap/roles/audit/source-verify.
