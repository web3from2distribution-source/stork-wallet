# Security and release status (NOT_DEPLOYED)

This source is for public scrutiny only. No contract deployment, wallet connection, signing, transaction, gas spend, verification submission, audit claim, or real-fund use is authorized.

## Fail-closed application behavior

The browser UI has no configured RPC endpoint or trusted deployment address. Its prior Polygon factory, verifier, EntryPoint, token, issuer, and registry references are historical and are not used as trust anchors. Saved vaults are not auto-opened. The UI's transaction, permit, recovery, and UserOperation paths reject while the deployment status is `NOT_DEPLOYED`; the WOTS spend signer is guarded before use. Any remaining local key-generation self-check is isolated and does not submit or authorize an operation.

## Unresolved trust and implementation work

- Exact release source commit, compiler settings, constructor arguments, deployment addresses, runtime hashes, and exact-match packs for split-factory-51A are unknown. The app must remain disabled until authoritative values and verified source artifacts are supplied.
- The public contract repository contains the split-factory design, but its current size-check script excludes artifacts whose file path contains `Deploy`; the deployer contracts are therefore not covered by its EIP-170 gate. See `CONTRACT_PREP.md`.
- Trust-anchor UI no longer treats user-entered labels as proof of distinct hardware keys. Hardware-key attestation, issuer-signed mobile ID/ePassport verification, live-face challenge, and platform trust-anchor wiring are not implemented. No identity/authenticity claim is established.
- New-generation successor commitment, issuer authentication, pinned permits, and automatic state synchronization are not implemented in this UI.
- BAV storage/enrollment/content/migration are not implemented here. Current price: $0.45/GB/year, round up to the MB, $0.01 minimum, no refund, tax included, renewal prospective. No monthly rate is current.
- CSP still permits inline scripts. This is a known hardening gap; do not claim strict CSP.
- Independent audit, exact-head proof, legal review, and human release decisions remain open.

## Historical record precedence

Rulings 78A-80 (`docs/RULINGS-78A-80.md`) are the current preparation boundary. Older deployment claims, addresses, transaction references, test reports, and review packages are historical only and superseded as current status by `NOT_DEPLOYED`. See `ARCHIVE_STATUS.md`.
