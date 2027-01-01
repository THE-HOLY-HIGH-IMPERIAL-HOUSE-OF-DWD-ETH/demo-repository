# Release Notes — `IMPERI-BERIT-MASTER-COVENANT-100.gslb` (`v002 // FINAL`)

[![Covenant-100 Release Verification](https://github.com/allodbirthrightheir102-ship-it/sovereign-institutional-wallet/actions/workflows/covenant-100-verify.yml/badge.svg)](https://github.com/allodbirthrightheir102-ship-it/sovereign-institutional-wallet/actions/workflows/covenant-100-verify.yml)

**Release Date:** 24 December 2026  
**Authority Class:** Root Sovereign Financial & Monetary Covenant  
**Signing Namespace:** `crown.sovereign.matrix.covenant100.2026`  
**Signing Principal:** `root@crown.sovereign.matrix`  

---

## 1. Root Identity & Cryptographic Anchors

| Anchor Dimension | Canonical Value / Identifier |
| :--- | :--- |
| **Document Reference** | `IMPERI-BERIT-MASTER-COVENANT-100.gslb` (`VERSION: 002 // FINAL`) |
| **Canonical Covenant Payload SHA-256** | `08932a2e3566a3799d1252cefd6da44243e55e16ea83ff99463607a079e4b914` |
| **Decentralized Identifier (DID)** | `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU` |
| **Researcher Identifier (ORCID)** | `0009-0002-7219-1363` |
| **Legal Entity Identifier (ISO 17442 LEI)** | `506700GE1G29325QX363` |
| **Root EVM Smart Contract** | `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48` |
| **Physical Enclave Anchor** | `HQ-BASE-01` (`ChIJP5RO5Cc7yIkR5jhtifTwkmA`) |

---

## 2. Verified Release Artifacts & SHA-256 Digests

| Artifact Filename | Type | SHA-256 Digest |
| :--- | :--- | :--- |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.pdf` | Formal PDF Whitepaper & Receipt | `ae7cf93ad780b234e174bec9f8cabc04d5dce5ea2d29a2386c2d1570547c3b70` |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.docx` | Editable Word Whitepaper & Receipt | `c580fb9ac0cf5f8862e4bf4306cc5579cf7be98e59493a59bfbab12a21f48ff8` |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Topology-2026-12-24.png` | 4-Tier Architecture Topology Diagram | `f44b691853165e44ccf9359e11f048d946f2bfb0fc09834751a3f7712c0d86b5` |
| `SHA256SUMS.txt` | Detached Checksum Manifest | `250abc87d962d4427de13e77a605a28332dcd48d3ac6ac617311de7822fc2937` |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld` | W3C Verifiable Credential v2 Receipt | `d954cf2435211041f4bd54a797fb9f00b47eecd242bb9e17096c1bf99e0e95a4` |
| `sign_covenant_100_receipt.sh` | Detached Ed25519 Signing Utility | `8bcd4cbce424e0c978382c558182f1f1272aff2366d8c54dcdf662b5ecb46191` |
| `assemble_release.sh` | Unified Release Package Assembler | `7a19183227f55cee1fa0ce3d4301040b66e924c981c8a444a6989658676a5719` |
| `.github/workflows/covenant-100-verify.yml` | GitHub Actions CI/CD Verification Workflow | `1c3bc86bee60ad5b75b588b41974f094b17ee6326ef5b2697e4b41596d1b66ea` |

---

## 3. Offline & CI/CD Cryptographic Verification Commands

### A. Verify SHA-256 Checksum Integrity
```bash
sha256sum -c SHA256SUMS.txt
```

### B. Verify Detached Ed25519 Signatures (`ssh-keygen -Y verify`)
Ensure `allowed_signers` contains the public key bound to `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU`:
```bash
for target in \
  SHA256SUMS.txt \
  Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld \
  Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.pdf \
  Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.docx \
  Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Topology-2026-12-24.png; do
  ssh-keygen -Y verify \
    -f allowed_signers \
    -I "root@crown.sovereign.matrix" \
    -n "crown.sovereign.matrix.covenant100.2026" \
    -s "${target}.sig" < "${target}"
done
```

### C. Assemble & Sign Unified `.tar.gz` and `.zip` Release Archives
```bash
chmod +x assemble_release.sh
./assemble_release.sh . ~/.ssh/id_ed25519_crown_root ./dist
```
