# Legal terms, privacy, and claims — decided L1B–L5A

Status: implemented 2026-12-27. This is plain-language product copy, not legal advice and not a substitute for counsel review. Where older copy conflicts with this file on L1B–L5A, this file controls until counsel-filtered final terms replace it. L6–L12 remain open; L6 is not decided here.

## L1B — Who you are contracting with (sole proprietor)

The operator is Arshad Khalil Redd, a sole proprietor, trading/site: dbprecept.us. There is no corporation or LLC between you and the operator for this service. Plainly: a sole proprietor is personally liable for the business's obligations, subject to applicable law and any enforceable limits in final counsel-reviewed terms; do not read any limitation, disclaimer, or "as-is" language as creating a separate legal entity or as eliminating personal liability that the law does not allow to be eliminated. Governing law and venue are intentionally not chosen in this copy: they remain open and counsel-filtered, and no jurisdiction, court, arbitration, or waiver is agreed by using this document alone.

## L2B — Every operator power, disclosed

No hidden operator power is authorized by this copy. The operator powers found in this repository and its prep docs are:

- Deployer/factory/registry roles named in `docs/AUDIT-LEGAL-PREP.md` (deployer, factory, registry, fee recipient, storage operator, content moderator) must be treated as operator powers until their deployed addresses and exact privileges are verified; this pass did not verify deployed privileges, so do not claim "no admin", "non-custodial in all respects", or "cannot pause/upgrade" for any deployed contract until that verification is published.
- A fee recipient, if configured, can receive fees the contracts direct to it; changing a fee recipient or fee parameter is an operator power if the deployed code permits it (unknown until verified, stated plainly).
- Any storage operator or content moderator role, if operated, can refuse, remove, or restrict hosted/off-chain content and accounts within the service, and can respond to legal process; moderation does not by itself move on-chain user funds unless deployed code separately permits it (unknown until verified).
- RPC, bundler, paymaster, relayer, hosting, and app-distribution operators (including third parties) can delay, censor, rate-limit, or refuse to relay/host; they are not promised to be neutral or always available.
- The operator can change this copy, the website/app, and off-chain services prospectively, and can suspend off-chain access for abuse, security, or legal compliance.
- Code search in this pass found no `onlyOwner`/`Ownable`/pause/upgrade power in this repo's own results; that is a search result, not proof about deployed bytecode or other contracts.

If a power is not listed here and is later found, it must be added here before it is relied on or marketed around.

## L3A — Exact security/recoverability claim

Exact claim: **designed PQ-safe/recoverable, unaudited**.

Limits, plainly: "designed" describes design intent, not proof. It is not a guarantee that the system is post-quantum safe, always recoverable, bug-free, or fit for real funds. It has not been audited (unaudited), recovery can fail (lost factors, bugs, chain/RPC failure, user error, or attacks), and no absolute claim such as "quantum-proof", "guaranteed recovery", or "always recoverable" is made.

## L4A — Biometric / State ID: on-device only, explicit consent

Biometric and State-ID checks, where offered, are on-device only and require explicit consent before use. Raw biometric or raw State-ID data must not be retained by the operator and must not be put on-chain. Only the minimum result/commitment/attestation needed for the feature may leave the device, and only as disclosed at consent time. If a feature cannot meet this rule, it must not be offered under this copy. Consent can be refused; refusal may disable that feature but must not be used to collect the raw data anyway.

## L5A — Minimum data, encrypted metadata, export and delete

Collect the minimum data needed to operate the feature the user asked for. Metadata that must be stored off-chain must be encrypted in transit and at rest where the operator controls storage, with access limited to the operator's need to run, secure, and legally comply with the service. Users have export and delete rights for their operator-held personal data/metadata, subject to legal holds, security/fraud records the law requires or permits retaining, and data already public on-chain (on-chain data cannot be deleted by the operator). Export/delete requests must not be conditioned on waiving L1B–L4A. Retention beyond the stated purpose is not authorized by this copy.

## Still open

L6, L7, L8, L9, L10, L11, and L12 remain open, including governing law/venue (counsel-filtered), audit commissioning, insurance, entity/tax, DMCA agent, accessibility, and any launch/real-funds decision. Nothing here authorizes contacting or commissioning anyone, spending, deploying, paying gas, signing, or releasing funds.
Operator-power addendum (from `docs/AUDIT-LEGAL-PREP.md` §3): a permit issuer, if operated, can issue and revoke permits within the permit system's rules; recovery guardians/guardians, if appointed, can participate in recovery as the recovery rules allow and a compromised or colluding guardian set is a risk to disclose, not hide. These are operator/user-appointed powers as applicable and must be named in UI copy wherever permits or guardians are offered.
