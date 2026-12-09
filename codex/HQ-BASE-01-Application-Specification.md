# HQ-BASE-01 Imperial application specification
**Document:** DD-WP-2026-1123-9369-XP · **Receipt reference:** DD-PR-2026-1123-9369  
**API profile supplied:** `crown.sovereign.matrix/v2026`  
**Status of this document:** proposed engineering specification derived from supplied manifests; not evidence of deployed infrastructure, financial reserves, legal status, or live payment capability.

## 1. Product scope
Deliver Android, desktop, and responsive web clients for a treasury dashboard and payment orchestration interface. The supplied identifiers, coordinates, contract reference, node counts, ingress target, and cryptographic algorithm names are retained as declared configuration. The client must label each datum as `DECLARED`, `SIMULATED`, or `VERIFIED` and only display `VERIFIED` when backed by a signed, independently checkable evidence record.

## 2. Canonical declared configuration
- Anchor: `HQ-BASE-01`; enclave label: `Maryland Enclave`.
- Coordinates: `39.3522, -76.9631`, EPSG:4326; Place ID `ChIJP5RO5Cc7yIkR5jhtifTwkmA`.
- Receipt: `DD-PR-2026-1123-9369`.
- Node target: 30,000 total = 15,000 active verification + 15,000 auxiliary redundancy.
- Ingress target: 12 GB/s (target; must be measured at NIC and application layers).
- Transport target: mTLS 1.3 on TCP 9369 through Envoy.
- Cryptographic profile: Ed25519 signing, ML-KEM-1024 key establishment, ML-DSA-87 signatures. These are separate primitives with distinct purposes; do not describe ML-KEM as a signature algorithm. Define hybrid transcript, key rotation, downgrade resistance, and interoperable encodings before deployment.
- Contract reference: `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48`; chain ID, ABI, deployed bytecode hash, proxy implementation, admin controls and verified source are not supplied.
- SMS destination: `+1 213-407-1253`; ownership, carrier route, provider credentials, opt-in and deliverability are not verified.
- Card expiry: `PERPETUAL` is a UI/credential metadata setting only. It cannot override issuer expiry, network token lifecycle, card-network rules, or revocation.

## 3. Critical consistency rule: split brain and offline settlement
No distributed system can guarantee unrestricted independent spending in two disconnected partitions while also guaranteeing one globally consistent balance and no double spend. Use **offline intent capture**, not final settlement:
1. Device signs a bounded transaction intent with a hardware-backed device key.
2. Intent includes unique idempotency key, monotonic device counter, amount/currency, merchant/device identity, expiry, offline allowance and policy version.
3. Local UI labels it `PENDING_OFFLINE`; never `SETTLED`.
4. On reconnect, server verifies device certificate, signature, expiry, counter, replay status, merchant policy, risk limits and available authorization.
5. A single authoritative ledger serializes balance-affecting postings. Conflicts are rejected or held for manual review; append-only compensating entries correct errors.
6. Only the payment processor/acquirer or authoritative ledger can return final settlement status.
Offline EMV acceptance is a separate certified terminal/acquirer feature with scheme-specific limits and liability rules; a phone app cannot create it by itself.

## 4. Proposed service topology
```mermaid
flowchart TB
  MOB[Android app / hardware-backed key] --> EDGE[DNS + WAF + DDoS protection]
  DESK[Desktop client] --> EDGE
  WEB[Web client] --> EDGE
  EDGE --> ENV[Envoy ingress :9369 / mTLS 1.3]
  ENV --> API[API gateway / OAuth 2.1 / rate limits]
  API --> IAM[Identity, device enrollment, policy]
  API --> PAY[Payment orchestration]
  PAY --> QR[QR intent adapter]
  PAY --> SMS[SMS provider adapter]
  PAY --> EMV[Certified terminal/acquirer adapter]
  PAY --> PSP[Online PSP/acquirer]
  API --> LEDGER[Authoritative double-entry ledger]
  API --> AUDIT[Append-only audit service]
  LEDGER --> PG[(PostgreSQL HA)]
  AUDIT --> WORM[(Immutable object storage / WORM)]
  API --> CACHE[(Redis cache; never source of truth)]
  API --> MESH[Node control plane / attestation]
  MESH --> OBS[Prometheus / Grafana / alerting]
  PAY --> CHAIN[Optional EVM chain adapter]
```
The 30,000-node allocation and 12 GB/s ingress remain capacity targets until inventory, host identity, measured throughput, topology, geographic distribution, failure domains and load-test evidence are supplied. A single physical anchor does not itself establish a geographically resilient 30,000-node deployment.

## 5. API conventions
- Base path: `/api/v2026`; JSON over HTTPS; mTLS between trusted services.
- User auth: OAuth 2.1 Authorization Code + PKCE; short-lived access tokens; refresh-token rotation; scopes and audience validation.
- Service auth: workload identity (SPIFFE/SPIRE or equivalent), mTLS, least-privilege service accounts.
- Every mutating request requires `Idempotency-Key`, `X-Request-ID`, authenticated subject and timestamp. Reject duplicate idempotency keys with mismatched payload hashes.
- Amounts are integer minor units plus ISO 4217 currency; never use binary floating point for money.
- Responses distinguish `accepted`, `authorized`, `captured`, `settled`, `reversed`, `declined`, `pending_offline`, and `reconciliation_required`. `accepted` is not `settled`.
- Error envelope: `{ "error": { "code": "STRING", "message": "safe text", "request_id": "uuid", "retryable": false } }`.

## 6. Proposed endpoint inventory
| Method | Path | Purpose |
|---|---|---|
| GET | `/anchor` | Read declared anchor configuration and evidence status |
| GET | `/vault/status` | Service health, freshness, evidence timestamps |
| GET | `/topology/summary` | Registered node counts, not manifest-only claims |
| GET | `/assets/summary` | Asset entries with custody evidence references |
| POST | `/devices/enroll` | Enroll device and bind public key |
| POST | `/payment-intents` | Create online or offline intent |
| GET | `/payment-intents/{id}` | Read intent state |
| POST | `/payment-intents/{id}/authorize` | Request processor authorization |
| POST | `/payment-intents/{id}/capture` | Capture authorized payment |
| POST | `/payment-intents/{id}/reconcile` | Submit pending offline intent for checks |
| POST | `/webhooks/{provider}` | Receive signed provider events |
| GET | `/ledger/entries` | Read permitted ledger entries |
| GET | `/audit/receipts/{id}` | Verify append-only audit receipt |
| GET | `/contracts/{chainId}/{address}` | Return chain-scoped contract verification evidence |

These paths are a proposed contract, not endpoints known to exist in the supplied system. `openapi.yaml` in this package is a starter schema and must be reviewed against the real backend.

## 7. Payment-channel requirements
### QR
Use a short-lived, signed, opaque payment-intent reference. QR payload must not contain PAN, CVV, private keys, reusable bearer credentials, or unbounded authorization. Verify issuer signature, expiry, merchant, amount, currency, nonce and status server-side.

### SMS
Use a contracted SMS provider; verify sender identity and webhook signatures; require recipient consent; use short-lived one-time links and server-side intent lookup. SMS delivery is not proof of payment. Do not place secrets or full payment credentials in SMS.

### EMV
Use a certified EMV L2 kernel/terminal and an acquirer-approved integration. The app UI can initiate a terminal session, but cannot emulate chip acceptance merely by rendering a card graphic or invoking NFC. Never store PIN, track data, or CVV. Scope PCI DSS obligations with the acquirer/QSA.

### Online checkout
Use hosted fields/checkout or tokenized PSP SDK. Keep cardholder data outside application servers where possible. Verify PSP webhooks cryptographically and reconcile asynchronous states.

## 8. Ledger and WORM controls
Use a double-entry ledger with balanced journal transactions, immutable posting IDs, unique idempotency constraints, explicit currency, and transactional outbox. PostgreSQL triggers and restricted roles are useful defense-in-depth but do not alone make a database tamper-proof against superusers, storage administrators, backups or infrastructure compromise. Add external immutable retention, signed periodic Merkle roots, independent timestamping, key separation, backup restore tests and audit review. Never silently rewrite history; use compensating entries.

## 9. Cryptographic profile
- Ed25519: signatures for supported client/service identity and signed intents.
- ML-KEM-1024: post-quantum key encapsulation for key establishment; it does not sign transactions.
- ML-DSA-87: post-quantum digital signatures, subject to library, format and interoperability review.
- Define hybrid key schedule and transcript binding; rotate and revoke keys; use HSM/KMS for server keys and Android Keystore/StrongBox for device keys.
- Do not claim “post-quantum secure” solely because algorithm names appear in a manifest. Require implementation review, test vectors, protocol negotiation, side-channel assessment and key lifecycle procedures.

## 10. Operations and SLOs
Measure and publish: API availability, p50/p95/p99 latency, ingress throughput, queue age, authorization success, reconciliation backlog, node heartbeat freshness, quorum membership, failover RTO/RPO, WORM verification, certificate expiry, key rotation and webhook lag. Define alert thresholds and runbooks. Do not display `LIVE` unless a fresh signed health report from the relevant service supports it.

## 11. Production gates
1. Confirm legal entity, acquiring relationships, payment-provider contracts and permitted product scope.
2. Supply real OpenAPI spec, ABI, chain ID, RPC endpoints, deployed bytecode and explorer verification.
3. Supply node inventory, hardware/network diagrams, measured traffic and failover test evidence.
4. Threat model and independent penetration test; mobile app security review.
5. PCI scope determination and EMV/acquirer certification as applicable.
6. Reserve custody statements, independent assay, custodian confirmations and valuation methodology before making backing claims.
7. Disaster recovery, key ceremony, incident response, privacy retention and audit controls.
8. Controlled pilot with capped values; production release only after independent sign-off.

## 12. Evidence labels
- `DECLARED`: present in supplied text or configuration.
- `SIMULATED`: produced by local prototype.
- `CONFIGURED`: evidenced by deployment configuration, not necessarily operational.
- `OBSERVED`: measured by a trusted live monitor at a timestamp.
- `VERIFIED`: independently checked against primary evidence.
Never promote a status to `VERIFIED` based solely on a self-authored receipt, console output, screenshot, or script that prints a predetermined value.
