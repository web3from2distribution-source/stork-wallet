# Stork Wallet fixed generation — issues found and fixed in review

Status: **review candidate, not deployed, not live, not validated.** Current deployed Stork wallets remain test-only. Do not fund them with real value. This package is the Exodus 40-audit + 21-step refinement + size/bytecode review, reviewed by Luna before upload. Foundry execution remains unrun and labeled unrun. Guardian, issuer, factory owner, treasury, cap denomination, ABI restore, NFT-removed-path transaction pin, deployed commit/settings/args, and PolygonScan identity remain owner decisions/unknowns.

## Critical fixes

1. **Unsigned `nextPkHash` substitution.** Old `validateUserOp` verified WOTS over `userOpHash` only, then set `currentWotsPkHash = nextPkHash`. A mempool/bundler observer could substitute their own `nextPkHash` during a legitimate spend and rotate the wallet to their key. Fixed: `nextPkHash` is inside a domain-separated WOTS-signed digest bound to chain, wallet, userOpHash, index, current pkHash, EntryPoint nonce, and callData hash. Substitution invalidates the signature; malformed signatures return `SIG_FAILED` without burning the index.
2. **Reusable public identity recovery.** Old `replaceStuckOperation(identityRecovery, replacementWotsPkHash)` had no caller restriction and the secret traveled in plain calldata, becoming public and reusable forever after first use. Fixed: reusable secret path removed. Recovery is guardian-proposed, delay/cancel, one-time, expiring, auto-cancelled by any successful live-key validation; proposal overwrite cannot reset the delay.
3. **NFT permit drawing removed-path / ERC1155 callback unreachable.** Found in adversarial review of the fixes. Fixed so permit kind binding cannot be crossed and ERC1155 receive path is reachable under its own permit.

## Authority and permit fixes

4. Permit issuer bounded by hard ceilings and expiry in code; unlimited-cap/far-future issuance path closed, with cap denomination still an owner decision: `1_000_000 ether` equals 10^24 raw units and is not a practical USDC bound. Per-asset/per-kind ceilings recommended.
5. Factory owner changes bounded: creation fee, fee recipient, and ownership changes are timelocked proposal/execute/cancel, not instant.
6. Permit use binds asset, recipient, cap, expiry, spender/operator, and kind; spent/drawn before external calls where required.
7. Removed-path/CCTP/QuickRemoved-path/NFT paths preserved permit-bound: POL to USDC QuickRemoved-path, USDC CCTP burn, combined POL removed-path, ERC721 and ERC1155 sends; `minOut`, deadline, mint recipient, allowance reset to zero.
8. Direct-call bypasses revert for wallet execution and BAV settlement paths; wrappers cannot be skipped by calling inner functions directly.
9. Replay, copied calldata, mempool substitution, front-running, same-block revoke/use, guardian abuse, and factory-owner abuse were adversarially retested across cycles.
10. Prefund and validation failure handling reviewed; signature failure does not burn the WOTS index.
11. Reentrancy and external-call ordering reviewed; permit draw/spend precedes external calls where value moves.

## Naming, license, and proof-claim fixes

12. Plain WOTS naming restored. No WOTS+ bitmask was found, so WOTS+ wording is not used for this generation.
13. BAV paired-content WOTS standing unlock preserved separately; Stork spend keys rotate per spend. NFT removed-path worked by owner report; exact public transaction pin still owed, no hash invented.
14. 76/76 replay claim scoped to TMerlini, Dec 20, 2026, commit `8a2cf0a0`; it does not automatically transfer to current HEAD `dcdd0f6` or deployed bytecode.
15. Factory proof scoped: exact-match verified on PolygonScan, solc 0.8.24, optimizer 200, `pairCount` 3, creation fee 0, no proxy flag. Nine other contracts remain unverified on PolygonScan; exact-similar matches 0.
16. License/SPDX/free-to-use conflicts flagged for owner decision; proprietary Stork/BAV framing kept, permits free.
17. Public proof wording narrowed: Stork WOTS vault factory live on Polygon, unaudited and partially tested; current wallets test-only until fixed generation is Foundry-tested, deployed, source-verified, and audited.

## BAV bulk-mint fix carried in package

18. Artist bulk-minting own workpiece quotes mint fees plus gas, no sale price paid to self. Fan bulk-minting quotes sale price plus mint fees plus gas. Paired example in package: 100 x $0.25 artist $1.00 + gas, fan $26.00 + gas. Exact $0.57 workpiece case still to be added as paired test: artist 10 = $0.10 + gas, fan 10 = $5.80 + gas.
19. Canonical BAV registry not proven by exact-match alone; four generations listed, none invented as canonical.
20. V2 review verdict: 3,024 checks were shallow, 3,000 quoteMint repeats; stale uncompiled claim, simplified ABI, and untested success motions named.

## Size and bytecode review

21. Size sweep: solc 0.8.24, Cancun, optimizer runs 1/50/200/1000/10000, viaIR off/on, 60 compilations, 55 succeed. BAV registry legacy pipeline stack-too-deep at every runs setting; viaIR required.
22. Chosen setting runs 200 viaIR runtime sizes: verifier 1,139 bytes, wallet 8,144, permit registry 3,485, factory 15,942, BAV registry 10,137, campaigns 2,264. No EIP-170 or initcode breach.
23. Library extraction not adopted: no contract near the limit except factory embedding creation code; external delegatecall would add trust, linking, and verification complexity for size not needed. Editable source retained; creation and runtime bytecode artifacts include hashes, settings, and link references. No opaque bytecode-only logic.
24. Rerun after size work: 399 checks, no failures, Criticals not reintroduced. Foundry remains unrun.

## Still open before deploy

- Foundry test execution.
- Guardian, issuer, factory owner, treasury role holders.
- Cap denomination and per-asset ceilings.
- ABI restore versus declared ABI break for predict views and `usedWotsPkHash`.
- NFT-removed-path transaction pin.
- Deployed commit/settings/constructor args for old generation verification packs.
- PolygonScan submission identity and source verification for fixed generation after deploy.
- Independent audit.

Nothing in this upload deploys, migrates, submits, posts, or transacts.
