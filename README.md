# Stork Wallet — deployment preparation (NOT_DEPLOYED)

**Designed PQ-safe/recoverable, unaudited, NOT_DEPLOYED.** Limits, plain: design intent only, not proven and not guaranteed; no audit; not deployed; do not use with real funds; recovery is not guaranteed; only documented paths are supported and other asset actions are unsupported; costs are not stated as zero.

This repository contains a static UI prototype and historical review artifacts. It is **not deployed, not audited, not ready for real funds, and not authorized for wallet actions**. The intended UI state is read-only/local-only; current code must be kept fail-closed until stale network and wallet paths are removed or guarded.

## Current gates

- Generation: split-factory-51A. Exact factory, verifier, registry, and EntryPoint addresses, source commit, compiler settings, and bytecode hashes are unknown and intentionally unset.
- Exact-match packs: pending. This checkout does not contain the authoritative split-generation source/build outputs or current pack inputs, so no pack is claimed to match current sources. See [`CONTRACT_PREP.md`](CONTRACT_PREP.md).
- Storage price: **$0.45/GB/year, round up to the MB, $0.01 minimum, no refund, tax included, renewal prospective** under rulings 25A/76. No monthly storage price is current.
- Audit, identity/trust-anchor proof, legal review, and release authorization remain open. No deployment, funding, signing, verification submission, or external outreach is authorized.

## Local checks

```sh
python3 tools/proof_check.py
! python3 tools/verify_packs.py # expect FAIL: pack BLOCKED, fail-closed
python3 -m unittest discover -s tests
python3 tools/check_ui_scripts.py
```

The Foundry files and test reports under `foundry-update-2026-12-24/` are historical artifacts, not executable tests for current contract sources. The current checkout has no contract source tree and no Foundry project configuration. Historical zips and reports are explicitly listed in [`ARCHIVE_STATUS.md`](ARCHIVE_STATUS.md); they are not current deployment evidence.

## Source and license

This repository is published for scrutiny. See [`LICENSE`](LICENSE) for the license terms.
