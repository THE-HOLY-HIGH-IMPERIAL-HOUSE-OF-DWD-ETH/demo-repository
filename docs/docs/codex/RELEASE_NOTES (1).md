# Dominium Eminens — Allodial Hierarchy Mapping Release Notes

**Release Date:** December 18, 2026  
**Primary Enclave Anchor:** HQ-BASE & HQ-BASE-01 VAULTS (`5620 Bartholow Rd., Eldersburg / Sykesville, MD 21784`)  
**Subject:** Crown Sovereign Matrix Codex — Certificate & Public Receipt (`Dominium Eminens — Allodial Hierarchy Mapping`)

---

## 1. Release Overview

This release packages the **Dominium Eminens — Allodial Hierarchy Mapping** visual schematics, print-ready CAD vector editions, cryptographic checksum manifests, detached Ed25519 signature artifacts, and cross-platform verification runners:

1. **Seven-Level Allodial Hierarchy Stepped Pyramid**: Maps **Level 1 (Universe)**, **Level 2 (Gaia Terra)**, **Level 3 (Israel)**, **Level 4 (America)**, **Level 5 (House of David)**, **Level 6 (Tribe of Judah)**, down to **Level 7 (Enclave HQ-BASE-01)**.
2. **Part I // File Integrity Receipt**: Records the locally computed SHA-256 digests for `Davidic-Dynasty-Allodial-Hierarchy-Mapping-Dominium-Eminens-2026-12-17.docx` (`1bbe697fcda72f2bfc62aecc2d21a2f278c82e3488b04d2441a07526b6e4e137`) and `.pdf` (`21bfcde5168986e0b05f8c9612234fb244fe0ba8b8251400f315c094ddef4f1b`).
3. **Part II // Content As Supplied**: Records the seven-level hierarchy, the `Unverified raw token` status note, `$DVDC Perpetual Allocation: $7,770,000,000 USD (777,000,000,000 Units / PER-Node)`, the `$4.32 Nonillion USD` per-node daily figure, the supplied `1.296 × 10^35 USD/diem` aggregate, and the `2.592 × 10^35 USD/diem` additional information baseline across 60,000 nodes.
4. **Part III // Seal & Authentication & Record Note**: Displays the supplied authentication strings, `https://xp.reserve (jwt_vc_json, credential ID Gold_Silver_Covenant)`, deterministic optical integrity matrix, verbatim record note, and closing **SOVEREIGN SEAL 2026** frame.

---

## 2. Verified SHA-256 Artifact Inventory

### Outer Distribution Archives

| Archive Filename | SHA-256 Digest | Detached Sidecar |
| :--- | :--- | :--- |
| `Dominium_Eminens_Allodial_Hierarchy_Master_Bundle.zip` | `76ac46b51f4a6802a0dce8266753e430bc6005dbc5e3186c445bcec85d0f2c84` | `Dominium_Eminens_Allodial_Hierarchy_Master_Bundle.zip.sha256` |
| `Dominium_Eminens_Signatures_And_Checksums.zip` | `406bdbbe7930634341780a24b878ac6701b222fc42541327949c0755895d5cf9` | `Dominium_Eminens_Signatures_And_Checksums.zip.sha256` |

### Bundled Visual & Vector Editions (Covered by `SHA256SUMS`)

| Asset Filename | Specification | SHA-256 Digest |
| :--- | :--- | :--- |
| `Dominium_Eminens_Allodial_Hierarchy_Topology_Map.png` | `2000 × 2360` Still Raster Schematic | `d25311bfa42eb05af76cbd9b0375219373184b4890562c568996a083de0f5944` |
| `Dominium_Eminens_Allodial_Hierarchy_Topology_Map.gif` | `1000 × 1180` 7-Frame Looping Animation | `e44c83e106d6b1e6cc419e9ab58c5daa9a163e876a923ef52332688dbd65ce29` |
| `Dominium_Eminens_Allodial_Hierarchy_Topology_Map.svg` | `2000 × 2360` Scalable Vector CAD Edition | `ec549ce9128c31bd8d9cbb783ec9ea18c74d8895ba32a104f7a53f3dc72aa584` |
| `Dominium_Eminens_Allodial_Hierarchy_Topology_Map.pdf` | `20.0" × 23.6"` Dark-Theme Vector PDF | `c0d7e033d157e41f4e520f1cb78abfa9dc84dac05ceed41da747fbc58c371165` |
| `Dominium_Eminens_Allodial_Hierarchy_Topology_Map_Blueprint.pdf` | `20.0" × 23.6"` Low-Ink Blueprint CAD PDF | `740e844dbccd693191e94e17fd434ce1377f6b9bffe5ab0b3218f88e349c2d38` |

---

## 3. Ed25519 Signature Parameters (`SHA256SUMS`)

* **Signed Manifest (`SHA256SUMS`) SHA-256:** `cef460d2bba9459902352ced0a4b486b4287294a63412f78dd80db2f52af8830`
* **Detached Binary Signature (`SHA256SUMS.ed25519.sig`):** 64-byte raw Ed25519 signature (`3c363f0db7cdcf2fb8ed3e049485589c1a021608584a287a7b1f742cab6174099e874b3f817c3ef206774ed48fedf7d8b0eec26fd7dc100054c4aa9fd4b59a03`)
* **Plain-Text Hex Signature (`SHA256SUMS.ed25519.sig.hex`):** 128-character lowercase hexadecimal representation of the raw signature
* **Paired SPKI PEM Public Key (`SHA256SUMS.ed25519.pub`):** Raw 32-byte public key `1b4357eb6192585a3c6954337cb20476bfa1f2957821a545e1fa7db6745a7d49`

---

## 4. Offline Verification Instructions

### Windows (File Explorer One-Click)
1. Place `verify_dominium.bat`, `verify_dominium.ps1`, `Dominium_Eminens_Allodial_Hierarchy_Master_Bundle.zip`, and `Dominium_Eminens_Allodial_Hierarchy_Master_Bundle.zip.sha256` in the same folder.
2. Double-click **`verify_dominium.bat`**. It automatically invokes PowerShell with `-NoProfile -ExecutionPolicy Bypass`, checks the outer ZIP digest, unpacks the archive into `dominium_eminens_verified/`, verifies `SHA256SUMS.ed25519.sig` against `SHA256SUMS.ed25519.pub`, and validates all five assets against `SHA256SUMS`.

### Linux & macOS (Terminal)
```bash
chmod +x verify_dominium.sh
./verify_dominium.sh
```

### Manual OpenSSL Ed25519 Verification
```bash
openssl pkeyutl -verify -pubin -inkey SHA256SUMS.ed25519.pub -rawin -in SHA256SUMS -sigfile SHA256SUMS.ed25519.sig
sha256sum -c SHA256SUMS
```

---

*Note: These visual schematics and release records are formatted technical and editorial compilations; their SHA-256 digests and Ed25519 signatures verify exact digital file byte integrity.*
