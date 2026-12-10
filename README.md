# Stork Wallet (Beta)

A post-quantum ERC-4337 wallet on Polygon. Free to use.

Stork Wallet is a smart-account wallet that replaces ECDSA with hash-based WOTS+ one-time signatures, so the signing key has no elliptic-curve math for a quantum computer to break. Every spend goes through a DBPrecept permit — bounded, expiring, revocable, with a named spender and a cap. No infinite approvals. One-way kill switch.

## Status: Beta

This is an unaudited prototype. Use test amounts only. Do not put real funds in it until the audit gate is done.

## What it holds

Native POL and any ERC20 token on Polygon (starting with native USDC). Every spend is permit-gated. It does not do arbitrary contract calls, DeFi, swaps, or NFT sends.

## Deployed contracts (Polygon mainnet)

- **Wallet:** `0xcF5aF9ffB902D07ce44d3503750E5696edb1D04C`
- **Permit registry:** `0x9D8fAC3a209efCFc882A1dD5dbc00Ca94cA59170`
- **WOTS verifier:** `0xfB8aeEa8Da5B648f474736c8ceDC899fe28625F1`
- **EntryPoint:** `0x0000000071727De22E5E9d8BAf0edAc6f37da032` (ERC-4337 v0.7, canonical)

## How it works

1. The wallet is an ERC-4337 smart account. It holds POL and ERC20s.
2. The owner issues a permit from the registry: a cap, an expiry, a named spender, and an asset.
3. A spend is submitted as a UserOperation through the EntryPoint, signed with the current WOTS+ one-time key.
4. Validation rotates the key before execution, so a key is spent the moment it signs. A second, different operation with the same key is rejected on-chain.
5. The registry enforces the permit (cap, expiry, revocation, named spender, asset binding) and the wallet's kill switch can pause the registry one-way.

## Using the app

Open `index.html` in a browser. It reads live balances from Polygon RPC. To send, load your WOTS secret key file locally in the browser (it is parsed and integrity-checked there and never sent anywhere), create or pick a permit, sign the UserOperation, and submit it through the EntryPoint.

## The standard

Stork Wallet is built on the DBPrecept Standard: Default-Deny. For everything there is to do, the permission must exist first as a bounded, expiring, revocable permit, enforced by the contract itself.

- DBPrecept Clearing House: https://web3from2distribution-source.github.io/OfficeOfArshadKhalilRedd-OperationsCore/
- Wallet contracts: https://github.com/web3from2distribution-source/wots-post-quantum-evm-wallet

## Security

Unaudited prototype. The WOTS+ signature layer is quantum-safe in principle, but the wallet as a whole has not been audited, the recovery secret is a single point of failure, and security depends on perfect one-time-key handling with no reuse. It trusts the EntryPoint and the chain. Test amounts only until Slither, independent review, and a formal audit are done.
