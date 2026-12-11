# Stork Wallet (Beta)

Stork Wallet is a post-quantum vault for the EVM — built to be visited like a bank, not spent from like a pocket wallet.

Live app: https://web3from2distribution-source.github.io/stork-wallet/

Stork Wallet secures funds that sit idle. Every withdrawal is deliberate: a one-time WOTS+ key signs, burns, and rotates, under a bounded, expiring, revocable DBPrecept permit. That ceremony is the security. It is meant to be used as often as you would visit the bank — not for constant in-and-out movement.

It is a smart-account vault that replaces ECDSA with hash-based WOTS+ one-time signatures, so the signing key has no elliptic-curve math for a quantum computer to break. Every spend goes through a DBPrecept permit — bounded, expiring, revocable, with a named spender and a cap. No infinite approvals. The contracts are fully immutable: no pause, no kill switch, no admin controls.

## Status: Beta

This is an unaudited prototype. Use test amounts only. Do not put real funds in it until the audit gate is done.

## What it holds

Native POL and any ERC20 token on Polygon (starting with native USDC) — funds meant to sit idle under vault discipline, not to move constantly. Every spend is permit-gated. It does not do arbitrary contract calls or DeFi. NFT sends and swaps are supported via permit-gated paths.

## Deployed contracts (Polygon mainnet)

- **Factory (live, deployed 2026-12-10):** `0x4a33F5ed8eB1B6A3c135b3d280D06163aa6F0e57`

- **WOTS verifier:** `0xfB8aeEa8Da5B648f474736c8ceDC899fe28625F1`

- **EntryPoint:** `0x0000000071727De22E5E9d8BAf0edAc6f37da032` (ERC-4337 v0.7, canonical)

Vaults are created through the live app / factory — there is no single deployed vault to use. The earlier wallet `0xcF5aF9ffB902D07ce44d3503750E5696edb1D04C` (with permit registry `0x9D8fAC3a209efCFc882A1dD5dbc00Ca94cA59170`) is bricked: its key file was lost, it can never sign, and any funds in it are stuck and unrecoverable. Do not use it.

## How it works

1. The vault is an ERC-4337 smart account. It holds POL and ERC20s.

2. The owner issues a permit from the registry: a cap, an expiry, a named spender, and an asset.

3. A withdrawal is submitted as a UserOperation through the EntryPoint, signed with the current WOTS+ one-time key.

4. Validation rotates the key before execution, so a key is spent the moment it signs. A second, different operation with the same key is rejected on-chain. The rotation and key-file ceremony are by design — a deliberate vault visit, not daily spending friction.

5. The registry enforces the permit (cap, expiry, revocation, named spender, asset binding). The contracts are fully immutable: there is no kill switch, no pause, no rotateIssuer, and no rotateRecoveryKey.

## Using the app

Use the live app at https://web3from2distribution-source.github.io/stork-wallet/ (or open `index.html` in a browser locally). It reads live balances from Polygon RPC. To withdraw, load your WOTS secret key file locally in the browser (it is parsed and integrity-checked there and never sent anywhere), create or pick a permit, sign the UserOperation, and submit it through the EntryPoint.

## The standard

Stork Wallet is built on the DBPrecept Standard: Default-Deny. For everything there is to do, the permit gates it. Nothing happens by default.

- DBPrecept Clearing House: https://web3from2distribution-source.github.io/OfficeOfArshadKhalilRedd-OperationsCore/

- Wallet contracts: https://github.com/web3from2distribution-source/wots-post-quantum-evm-wallet

## Security

Unaudited prototype. The WOTS+ signature layer is quantum-safe in principle, but the wallet as a whole has not been audited, so assume bugs exist and keep amounts tiny.
