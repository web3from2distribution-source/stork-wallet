# Site rulings status

8B: upfront warning banner in index.html. 4A: Google Fonts removed (system fonts); qrcode-generator 1.4.4 vendored at vendor/qrcode.min.js sha256 bb2365e4902f4f84852cf4025e6f6a60325a682aeafa43fb63b7fc8f098d1ef2 (20768 bytes); CSP meta added (inline script still requires unsafe-inline - remaining gap, do not claim strict CSP); key-file download is now password-encrypted AES-256-GCM/PBKDF2-SHA256 310k and import decrypts it; no plaintext seed/secret download in that flow.

PARTIAL/BLOCKERS: app still calls the deployed old-generation factory/createWallet and old permit/signing flows; it does not yet implement new-generation successor commitment, WOTS issuer auth, pinned permits, or syncState()/issuerSyncState() automatic sync (5A/1/2/6 client side) because the new generation is not deployed and factory exceeds EIP-170 (contract LOOPHOLES.md 51). Removed-path UI remains in code but is excluded from launch core under 12C (NFT custody only) and must not be offered at launch. MetaMask is create/open/pay only, never issuer/recovery root (50B/2A). 9A/13C/14B/50A Information Bank identity, BAV storage subscription, biometric recovery (7 of 21, >=2 Body) are not implemented; enrollment minimum open. 10A exact-match PolygonScan verification and 11A proof at exact HEAD required before real-fund/verified claims.

## Rulings 15-34/50/60 2026-12-26
Panel added; contracts modules c7e82a5. App ABI/UI partial until loophole51. No deploy/signing/connection.

## Rulings 36-48/51A
Split factory contracts 6c312f0, NOT_DEPLOYED, audit/exact-match gates open, app ABI createWallet 4-arg.

## 35B/49A
Fresh start: old deployed generation is test-only historical, not current truth. ESTP9 engine itself, plain source public, app very limited logic elsewhere. NOT_DEPLOYED.

## 64A correction
Ruling 64A supersedes 64A+B; no vendor at all. On-device only: State ID authenticity, live face, fresh challenge, no raw retention. No external verifier authority or attestation path. Cross-reference: wots-post-quantum-evm-wallet RULINGS_58_60.md and src/modules/RulingsModules.sol at 9667745 (StateIdAttestation64 removed). Partial plain: app has no on-device State ID authenticity/live-face implementation yet, so no authenticity claim is proved. Roster65 not decided. NOT_DEPLOYED; no deploy/gas/signing/wallet/verification submission/Luna release.
