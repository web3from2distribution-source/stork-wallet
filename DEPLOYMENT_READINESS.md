# Deployment readiness and ruling inventory

Status: **NOT_DEPLOYED**. This inventory distinguishes records and copy present in this repository from implemented, testable behavior. It is not a legal, audit, or deployment-readiness claim.

## Present in this repository

- Rulings 78A-80 are recorded as the current boundary: public scrutiny only; dbprecept first; grants/fintech held; no Tim EVM release; Hezuendama held as a later separate app.
- Ruling 76's current storage terms are recorded in UI/docs: $0.45/GB/year, round up to the MB, $0.01 minimum, no refund, tax included, renewal prospective.
- The static prototype includes local WOTS key-generation and encrypted key-file code, an upfront status warning, and system-font / vendored QR code assets. These do not establish deployment, identity, custody, or security. Inline-script CSP remains a known gap.
- The UI now reports the missing trust-anchor and identity proof instead of treating a text comparison as hardware-key verification.

## Remaining implementation and evidence

### Contracts — primary blocker

- This checkout has no production Solidity source or Foundry configuration. Its Solidity test files and size/build logs are historical.
- The public contract repository has split `StorkWalletFactory`, `WalletDeployer`, and `RegistryDeployer` sources, but its current EIP-170 size-check script excludes artifact paths containing `Deploy`. The deployers are therefore not checked by the stated all-deployables-size gate. Fix the checker upstream and run a clean current-source build before treating this gate as complete.
- Run the current-source Foundry unit, fuzz, invariant, mutant, proof-gate, and code-size suites; record exact commands/results. Historical logs do not substitute for rerunning them on the approved source revision.
- Source revision, compiler settings, constructor arguments, runtime bytecode hashes, deployed addresses, audit, and exact-match verification remain unknown or not performed. No contract changes are represented as complete in this repository.

### Wallet UI and trust anchors

- Exact split-generation deployment wiring and trusted factory/deployer/verifier/EntryPoint/identity/queue/storage addresses are not configured.
- New-generation WOTS successor commitment, issuer authentication, pinned permits, and state synchronization are not implemented in this UI.
- Opening a vault, permits, recovery, live balances, sending, and NFT operations are unavailable while `NOT_DEPLOYED`.
- Hardware-key attestation, issuer-signed mobile ID/ePassport verification, live-face fresh challenge, and platform trust-anchor integration are not implemented. No authenticity claim is established.

### BAV, legal, and release

- BAV enrollment, encrypted storage, content, migration, billing, and storage-service wiring are not implemented here. This repository contains pricing copy only.
- Legal terms, DMCA details, governing law/venue, tax mechanics, and independent counsel review remain human/legal decisions. No counsel contact is authorized.
- Independent security audit, exact-head proof, external source verification, owner inputs, and explicit release authorization remain open. Grants/fintech submissions, outreach, Tim EVM release, deployment, signing, and gas spend remain prohibited.

## Pack status

The byte-exact pack check is **blocked**, not passed. The old source bundles are monolithic historical artifacts; current production sources/build outputs are not checked into this repository, and `forge`/`solc` are unavailable in this environment. No new source or bytecode hashes are invented. See `PACK_MANIFEST.json` and `ARCHIVE_STATUS.md`.
