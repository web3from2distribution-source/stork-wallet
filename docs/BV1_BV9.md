# BV1-BV9 biometric gates (original, on-device, fail closed)

Implementation: `tools/bv_biometrics.py`; tests: `tests/test_bv_biometrics.py`.

| ID | Capture | Feature derivation (original code) |
|---|---|---|
| BV1B | camera | YuNet detection + SFace embedding, open models run on-device; pinned SHA-256 manifest required. Face is only a local gate: a verified WebAuthn **device** assertion (user-verified, RP/origin/challenge bound) is also required. Not Face-as-credential. |
| BV2C1 | camera | 21 hand landmarks -> wrist-distance ratios normalized by palm width. |
| BV9A | camera | Hand-geometry measurements -> mean-normalized ratios. |
| BV3A | camera / NIR camera | Masked iris code, minimum unmasked bits. |
| BV4B | dedicated NIR device only (760-940 nm); RGB camera rejected | Palm-vein feature vector. |
| BV5A | camera or wearable | PPG pulse-peak interval statistics; no live pulse rhythm, no pass. |
| BV6A+B | ECG sensor | BV6A morphology **and** BV6B RR-interval rhythm; both required. |
| BV7A | bioimpedance sensor | Multi-frequency log-magnitude and phase. |
| BV8A | EEG headset | Delta/theta/alpha/beta/gamma log band-power ratios. |

## Binding and privacy rules (enforced in code)

- Every attempt consumes its challenge: replay and probing fail closed.
- Challenge digest binds vault ID, session ID, epoch, expiry, and purpose.
  Wrong vault/session/epoch, stale capture, expired challenge, non-live
  capture, low quality, wrong device class, or dimension mismatch all deny.
- No vendor SDK or cloud service, no network imports, no raw retention:
  the raw byte buffer is zeroed on every path, and nothing biometric goes
  on-chain. The gate token is a local HMAC bound to the challenge digest.
- Templates are cancelable sign-flipped transforms under a device-local key.
  They remain sensitive: store only in the encrypted on-device vault, never
  with a vendor, never on-chain, and delete on epoch rotation/revocation.
- A pass is a local gate only. It does not sign, spend, deploy, or release
  anything by itself; the vault's normal authorization still applies.

## Licenses checked (2026-12-29)

Checked against the `opencv/opencv_zoo` model READMEs: YuNet is MIT,
SFace is Apache-2.0, and OpenCV is Apache-2.0. No model files and no
vendor code are bundled in this repository; the operator supplies pinned
local model files and records their SHA-256 hashes in the manifest, which
BV1B verifies before accepting an embedding. This module is original code
under this repository's own license. Other modalities use no third-party
models or SDKs; sensor firmware/drivers remain the operator's license duty.

## Partials, plain

- No hardware validation: no camera, NIR, PPG, ECG, bioimpedance, or EEG
  device was tested. Capture drivers and presentation-attack detection are
  host responsibilities; `live` and `quality` are host-attested inputs.
- No biometric accuracy claim: thresholds are starting points, with no
  measured FAR/FRR, demographic, aging, injury, or spoof testing. BV5A,
  BV7A, and BV8A signals are weak identifiers and must never be a sole factor.
- BV1B does not bundle or run YuNet/SFace here, and WebAuthn assertion
  signature verification is done by the host platform verifier; this module
  binds that verified result to the challenge and fails closed without it.
- Iris/palm-vein feature extraction from pixels is host/device-side; this
  module validates and matches the derived codes/features on-device.
- Not audited, not deployed, no signing/gas/spending/contact/release.

Run: `python3 -m unittest tests.test_bv_biometrics -v`
