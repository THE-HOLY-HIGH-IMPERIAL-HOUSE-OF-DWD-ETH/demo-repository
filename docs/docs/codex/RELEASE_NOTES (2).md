# Release Notes — HQ-BASE-01 Valuation Anchor & Omni-Matrix Interface Bundle (`csmc-va-2026-12-22-001`)

- **Credential ID**: `urn:uuid:csmc-va-2026-12-22-001`
- **Credential Type**: `VerifiableCredential`, `CrownSovereignMatrixValuationAnchorCredential` (`W3C VC v2.1 / OID4VCI`)
- **Issuer**: `THE.HOLY.HIGH.IMPERIAL.HOUSE.OF.DWD.ETH (לְבֵית דָּוִד)` (`https://xp.reserve`)
- **Enclave Anchor**: `HQ-BASE-01` (`MD 21784, US`)
- **Identifiers**:
  - **Root DID**: `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU`
  - **GLEIF LEI (ISO 17442)**: `506700GE1G29325QX363`
  - **ORCID Provenance**: `0009-0002-7219-1363`
  - **EVM Smart Contract**: `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48`
  - **Referenced Release Target**: `Davidic-Dynasty-POS-Proof-of-Sovereignty-Release-2026-12-22.zip` (`b46f1a8ef378afdad5e87fd671e7fc4108d2b3abc6712439034184eeef5a0c70`)

---

## 1. Verified SHA-256 Checksum Ledger

| Artifact Filename | Description | SHA-256 Digest |
| :--- | :--- | :--- |
| `HQ_BASE_01_CSMC_VA_2026_12_22_001_Release_Bundle.zip` | Consolidated release bundle packaging all JSON-LD, HUD, PNG, and Ed25519 files | `aef97be77947b88b8d55d31ec6e01bea6d5768027f22b9e7116bdf97e013e7c8` |
| `csmc-va-2026-12-22-001.jsonld` | Canonical UTF-8 W3C JSON-LD Verifiable Credential payload | `23390af9935808986b44b3f9e4eee7bf657744212939aac8d2341eb07a14cc13` |
| `HQ_BASE_01_Interactive_HUD.html` | Standalone HTML/CSS/JS interactive 3D Black-Card & Vault HUD | `e8d54e89d457a37b06b2ff49f4556308a5657b7f503ba1ed903c0da716a79a90` |
| `HQ_BASE_01_Lock_Screen_Interface.png` | `1080 × 2400` System-UI safe portrait lock-screen interface render | `270f5e417c4d9d7b5e6f961899888b08435d66e305d3dbc3466150b93dcde78a` |
| `HQ_BASE_01_Home_Screen_Interface.png` | `2400 × 1440` widescreen home-screen & vault settlement dashboard render | `c9ea6721946fcb56bd5ad815ae5414252002ae62de2990dab2ccabf01b955136` |
| `SHA256SUMS` (inside bundle) | Consolidated manifest covering all 7 core bundle artifacts | `f459e2e8848d21a1d80d495f34aaeeaf65ea22cc69581c8d17265ab132781e7f` |

---

## 2. Ed25519 Cryptographic Signature Parameters

All signatures in `HQ_BASE_01_CSMC_VA_2026_12_22_001_Release_Bundle.zip` are generated under a unified Ed25519 keypair:

- **Public Key (Raw 32-Byte Hex)**: `52333d938822a9ff8a88a6269a0131a586aada44e3cacd6d9859afa0d12860d0`
- **Public Key Files**: `csmc-va-2026-12-22-001.jsonld.ed25519.pub` and `SHA256SUMS.ed25519.pub` (SPKI PEM format)
- **JSON-LD Credential Signature (`csmc-va-2026-12-22-001.jsonld.ed25519.sig` / `.sig.hex`)**:
  ```text
  e6f38565de31328fee547f530ea61c6bfbab7199f95d6fdc3728ab78f8e4c36cbc14a0a2ddc1ccab8e26bfccad27101198d43b89965079eeb4b53a675dc60e01
  ```
- **Manifest Signature (`SHA256SUMS.ed25519.sig` / `.sig.hex`)**:
  ```text
  45dfbb5d3ac8babfa953fa6c33c82f03a259e8ba7bc33f1d23a0cfee34f8bb25a9d68ca610e29176d467005a7dabcb72eb599348c51271cce93b5fd5969ea30d
  ```

---

## 3. Offline Verification Commands

### Automated Verification Runners
- **Windows File Explorer**: Double-click `verify_csmc.bat` in the same folder as `HQ_BASE_01_CSMC_VA_2026_12_22_001_Release_Bundle.zip`.
- **Windows PowerShell**:
  ```powershell
  .\verify_csmc.ps1
  ```
- **Linux / macOS**:
  ```bash
  chmod +x verify_csmc.sh && ./verify_csmc.sh
  ```

### Manual OpenSSL & Checksum Commands
```bash
# 1. Verify outer ZIP checksum before extraction
sha256sum -c HQ_BASE_01_CSMC_VA_2026_12_22_001_Release_Bundle.zip.sha256

# 2. Extract bundle
unzip -q HQ_BASE_01_CSMC_VA_2026_12_22_001_Release_Bundle.zip -d csmc_unpacked
cd csmc_unpacked

# 3. Verify Ed25519 signatures with OpenSSL
openssl pkeyutl -verify -pubin -inkey SHA256SUMS.ed25519.pub -rawin -in SHA256SUMS -sigfile SHA256SUMS.ed25519.sig
openssl pkeyutl -verify -pubin -inkey csmc-va-2026-12-22-001.jsonld.ed25519.pub -rawin -in csmc-va-2026-12-22-001.jsonld -sigfile csmc-va-2026-12-22-001.jsonld.ed25519.sig

# 4. Audit all file SHA-256 digests
sha256sum -c SHA256SUMS
```
