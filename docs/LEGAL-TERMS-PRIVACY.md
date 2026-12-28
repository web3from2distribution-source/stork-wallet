# Legal terms, privacy, and claims — decided L1B–L5A, L7A–L12A (L6 held)

Status: implemented 2026-12-27. This is plain-language product copy, not legal advice and not a substitute for counsel review. Where older copy conflicts with this file on L1B–L5A or L7A–L12A, this file controls until counsel-filtered final terms replace it. L7A–L12A are decided below. L6 (DMCA) is held pending the Tim repository/direct ruling; it is not implemented or decided here.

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

## L7A — Uploader liable; encrypted storage; no scanning; legal process only

The uploader is solely liable for content they upload, including its legality, accuracy, and whether they own or have every right needed to upload, store, and share it. The uploader is responsible for claims arising from their uploads. Uploading grants no ownership to the operator, only permission to store, transmit, and display the encrypted content as the uploader instructs.

Encrypted uploads are stored as provided. The operator does not scan, decrypt, read, or moderate the plaintext of encrypted uploads in ordinary operation, and does not promise that it can do so. For encrypted uploads, this section controls over any general moderation language elsewhere in this file. Metadata and security signals may be used to operate and secure the service, not to read uploaded content.

The operator will not voluntarily disclose, decrypt, remove, or restrict an encrypted upload except on the uploader's instruction or under valid legal process only — a court order, warrant, subpoena, or other binding lawful demand — and then only as that process requires. Where lawful and practicable, the operator will notify the uploader. This section creates no DMCA notice, counter-notice, agent, or takedown process; L6 is held pending the Tim repository/direct ruling and is not implemented here.

## L8A — Storage price, rounding, minimum, no refunds, tax included, prospective renewal

Where paid storage is offered, the price is $0.45/GB/year. Stored usage is rounded up to the nearest MB, and each purchase has a $0.01 minimum charge. There are no refunds for unused time, unused space, deletion, or cancellation, except where non-waivable law requires one. Taxes are included in the stated price; tax is not added on top of it. Renewal changes are prospective only: a changed price applies only to a renewal term that begins after notice of the change, never retroactively to a term already paid for. A user who does not accept a renewal price may decline renewal and export or delete stored content before that renewal term begins. This section creates no charge where no paid storage is bought.

## L9A — Exact claims and plain limits

The exact claim only is: **designed PQ-safe/recoverable, unaudited**. Its plain limits must appear with it wherever it is used: "designed" is intent, not proof; the system is unaudited; recovery can fail; and no claim is made that it is quantum-proof, guaranteed recoverable, safe, secure, audited, insured, legally compliant, or fit for real funds. Storage and price claims are limited to L8A. Source scrutiny under L11A is not an audit. No broader claim is authorized by this file, and any copy that states more must be corrected to this exact claim and these limits.

## L10A — Software only; no custody, yield, or token sale; counsel opinion later

This is software only. The operator provides software and related off-chain tools; it does not take custody of user keys, funds, assets, or content keys, and is not a bank, broker, exchange, custodian, or fiduciary. There is no yield, interest, earnings, or return promised or provided by the operator, and no token sale, token offering, or investment is offered here. Users control their own keys and assets and bear the risk of losing them. A counsel opinion is for later and has not been obtained; nothing in this file is a legal opinion, regulatory determination, or promise of legal compliance.

## L11A — Plain source scrutiny; ESTP9 separate

Published source is available for plain source scrutiny: anyone may read and inspect it, and test it as its license permits. Scrutiny, comments, or the absence of reported problems are not an audit, certification, endorsement, or guarantee. ESTP9 is separate from this product and these terms: it is a separate program or track with its own terms if any, and taking part or not taking part in ESTP9 does not change rights under this file and does not imply that this software is audited, safe, or endorsed.

## L12A — Bounded operations; withdraw and export always

Bounded operations: the operator may set reasonable rate, size, availability, abuse, security, legal-compliance, and capacity limits on off-chain services, change them prospectively, and suspend abusive off-chain access. Those limits must not trap user assets or data: withdraw and export remain available. A path for users to withdraw self-custodied assets and export their data and any keys they hold remains available even if other off-chain features are limited, suspended, or shut down, subject only to valid legal process, the operation of the relevant chain or network, and the user having their keys and credentials. On shutdown of an off-chain service, the operator will give reasonable notice and an export window where practicable. Because the operator has no custody under L10A, it cannot withdraw assets for a user who has lost their keys.

## Still open

L6 (DMCA) is held pending the Tim repository/direct ruling and is not implemented here. Still open, including governing law/venue (counsel-filtered), audit commissioning, insurance, entity/tax, DMCA agent, accessibility, and any launch/real-funds decision. Nothing here authorizes contacting or commissioning anyone, spending, deploying, paying gas, signing, or releasing funds.
Operator-power addendum (from `docs/AUDIT-LEGAL-PREP.md` §3): a permit issuer, if operated, can issue and revoke permits within the permit system's rules; recovery guardians/guardians, if appointed, can participate in recovery as the recovery rules allow and a compromised or colluding guardian set is a risk to disclose, not hide. These are operator/user-appointed powers as applicable and must be named in UI copy wherever permits or guardians are offered.
