# Split-factory contract preparation (NOT_DEPLOYED)

The deployable contracts are maintained in [`wots-post-quantum-evm-wallet`](https://github.com/web3from2distribution-source/wots-post-quantum-evm-wallet), not in this static-UI checkout. The repository's public `main` at review time is `b72419fe315ce36b524a587dc4e1d4548c3aeade` and contains the split `StorkWalletFactory`, `WalletDeployer`, and `RegistryDeployer` design. This is a source reference only; this document does not attest to its build or deployment.

## Contract gates before deployment

- The upstream size-check script `scripts/check_sizes.py` excludes artifact paths containing `"Deploy"` from the EIP-170 comparison. That also excludes deployable `WalletDeployer` and `RegistryDeployer` artifacts. **The <=24,576-byte gate is therefore incomplete** until the checker covers every deployable contract (while excluding test-only artifacts by explicit type/path, not the substring `Deploy`) and a clean build passes.
- The older factory sources embedded in this repository's dated ZIP archives are monolithic historical candidates. They are not the split-factory implementation and must not be used as current source or pack input.
- No deployment addresses, constructor arguments, source commit for release, compiler settings, runtime hashes, exact-match pack, or audit result are asserted here. `DEPLOYED_TRUTH.json` leaves these unset.
- `StorkWalletFactory.createWallet` depends on the externally configured identity module, signing queue, storage ledger, wallet deployer, registry deployer, EntryPoint, and verifier. Their source/build compatibility and constructor wiring must be verified together from an approved exact source revision before enabling the UI.
- Foundry test files and size logs in this checkout are historical records, not a current build. The Solidity production sources and Foundry project configuration are absent here; Forge/solc are also unavailable in this environment.

## Current disposition

No contract deployment, transaction, gas spend, signing, source-verification submission, or release is authorized. Fixing or validating the upstream contract suite is outside this repository's checked-out source and is not represented as complete by this documentation. The UI and deployment truth must stay fail-closed until the gates above are satisfied.
