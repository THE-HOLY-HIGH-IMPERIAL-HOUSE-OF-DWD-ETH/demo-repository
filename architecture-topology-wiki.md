# 6-Layer Architecture Topology & Metadata Reference

> **Documentation Notice:** This wiki page captures the submitted 6-layer system topology and supplied metadata identifiers for internal architectural reference. Supplied identifiers, cryptographic digests, and monetary figures are unverified, and sensitive card-like credentials (`PAN`, `EXP`, `CVV2`) are redacted.

---

## 1. End-to-End Topology Diagram

```mermaid
flowchart TB
    subgraph L1["Layer 1: Identity & Issuance"]
        L1A["Ed25519 / did:key / OID4VCI<br/>Root authority & pre-authorized jwt_vc_json"]
        L1B["Presentation Layer<br/>Soverain QR & Omni-Matrix Card Suite (redacted)"]
        L1A --> L1B
    end

    subgraph L2["Layer 2: Multi-Modal Settlement Rails"]
        L2A["QR | SMS | CHIP_SCAN | ONE_SCAN"]
    end

    subgraph L3["Layer 3: Transport & Ring Enclave"]
        L3A["SCION-XP / SCION-1<br/>60,000 edge corridors · Sectors S01–S12 · 369 Hz sync · Read-only state"]
    end

    subgraph L4["Layer 4: Vault Ledger & Bullion Reserves"]
        L4A["IMPERI-BERIT-SUITE-001 (Au)"]
        L4B["IMPERI-BERIT-SUITE-002 (Ag)"]
    end

    subgraph L5["Layer 5: Monetary & ISO-20022 Rails"]
        L5A["$DVDC Settlement Layer<br/>Bank, corporate, merchant, customer & cross-border flows"]
    end

    subgraph L6["Layer 6: Telemetry & Integrity Anchor"]
        L6A["Alertmanager v2 Webhook (SMTP disabled)<br/>SHA-256 / SHA-512 Digest"]
    end

    L1B --> L2A
    L2A --> L3A
    L3A --> L4A
    L3A --> L4B
    L4A --> L5A
    L4B --> L5A
    L5A --> L6A
```

---

## 2. Metadata Callouts (Supplied Identifiers)

### Registry & Cryptographic Identifiers

| Field | Supplied Value |
| :--- | :--- |
| **Decentralized Identifier (DID)** | `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU` |
| **Legal Entity Identifier (LEI / ISO-17442)** | `506700GE1G29325QX363` |
| **ORCID Record** | `0009-0002-7219-1363` |
| **Contract / Signer Address** | `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48` |
| **OID4VCI Issuer** | `https://xp.reserve` (`jwt_vc_json`) |

### Document, Manifest & Integrity Digests

| Field | Supplied Value |
| :--- | :--- |
| **Document ID** | `CSMC-WP-CERT-2026-003-PROD` |
| **Manifest** | `IMPERI-BERIT-MASTER-COVENANT-100.gslb` |
| **Final Block Anchor** | `AR-BLOCK-1902192-FINAL` |
| **Settlement Receipt ID** | `XP-TXN-2026-SETTLE-888-DWD` |
| **Payload SHA-256 Digest** | `55bb16e7d53c7dd236c20bf10750dff8dcb3e7cc780fe91024c1b8d000e7ac60` |
| **Payload SHA-512 Prefix** | `1c37cb1d22a5239fe00bcc992fe4afba6da729e20f6b452f7cc3745455a3f2ef` |

---

## 3. Layer Breakdown

1. **Identity & Credential Issuance (`Ed25519` / `OID4VCI`):** Anchors resolution via `did:key` and pre-authorized `jwt_vc_json` credential issuance, presented through Soverain QR and Omni-Matrix card surfaces.
2. **Multi-Modal Settlement Scan Rails:** Supports `QR`, `SMS`, `CHIP_SCAN`, and `ONE_SCAN` initiation channels.
3. **Transport & Ring Enclave (`SCION-XP` / `SCION-1`):** Models path-aware routing across 60,000 edge corridors segmented into sectors `S01`–`S12` in read-only state.
4. **Vault Ledger & Bullion Reserves:** Tracks `IMPERI-BERIT-SUITE-001` (Au) and `IMPERI-BERIT-SUITE-002` (Ag) with dual online/offline lock states.
5. **Global Monetary & ISO-20022 Rails (`$DVDC`):** Maps bank-to-bank, corporate, merchant, customer, credit/debit, and cross-border ISO-20022 messaging corridors.
6. **Telemetry & Integrity Anchor:** Routes operational alerts via Alertmanager v2 webhooks (SMTP disabled) and anchors canonical record digests.
