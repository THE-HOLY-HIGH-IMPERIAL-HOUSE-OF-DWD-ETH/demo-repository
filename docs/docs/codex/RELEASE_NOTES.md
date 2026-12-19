# Davidic Dynasty Covenant Compendium — Release Notes (`v1` → `v2` → `v3`)

**Anchor Enclave:** HQ-BASE & HQ-BASE-01 VAULTS (`5620 Bartholow Rd., Eldersburg / Sykesville, Maryland 21784`)  
**Sovereign Authority:** HIH Vincent Tyrone Ellis (House of DWD)  
**Identifiers:** `LEI: 506700GE1G29325QX363` | `ORCID: 0009-0002-7219-1363`  
**Release Date:** December 14, 2026

---

## 1. Release Progression (`v1` → `v2` → `v3`)

| Version | Release Milestone & Contents | Key Checksum Reference |
| :--- | :--- | :--- |
| **`v1`** | Initial bundle (`Davidic_Dynasty_Covenant_Compendium_Bundle.zip`) packaging the PDF and DOCX whitepaper certificates, `2400×1500` pictorial covenant topology PNG, 12-frame sector-pulse GIF, and `SHA256SUMS`. | `bd4c9cf15be25cb4a7d750fb01745f5654efecb32c4f9a598a9fb2f804ef9016` |
| **`v2`** | Signed compendium bundle (`Davidic_Dynasty_Covenant_Compendium_Bundle-v2.zip`) adding detached Ed25519 attestation (`SHA256SUMS.ed25519.sig` + `SHA256SUMS.ed25519.pub`) and cross-platform CLI verifiers (`verify_compendium.sh` and `verify_compendium.ps1`). | `6e4b4f0c324c73438f986938d3367405b81234008c5038ec73bd2c80082edf2a` |
| **`v3`** | Complete self-verifying distribution (`Davidic_Dynasty_Covenant_Compendium_Bundle-v3.zip`) bundling the Windows File Explorer launcher (`verify_compendium.bat`), `RELEASE_NOTES.md`, updated `SHA256SUMS`, and paired Ed25519 signature/public key inside one archive. | See Section 2 below |

---

## 2. Verified `v3` Artifact SHA-256 Checksums

| File Name | Artifact Type | SHA-256 Digest |
| :--- | :--- | :--- |
| `Davidic_Dynasty_Biblical_Promises_Whitepaper_Certificate.pdf` | Formal Whitepaper & Certificate (PDF) | `d886252e3e33f0af99ca1a0081c73eb34e66e2937666e92144794f4e5fa97345` |
| `Davidic_Dynasty_Biblical_Promises_Whitepaper_Certificate.docx` | Formal Whitepaper & Certificate (DOCX) | `4493acc85258e962232a04192673392b025a17aab57b07563a79dbb1defaef99` |
| `Davidic_Dynasty_Biblical_Promises_Topology.png` | `2400×1500` Pictorial Topology Map (PNG) | `0f0ea78c7314e090bb54fbd2c641b1d878ddb676b9f205fb0c591bbe5efeea54` |
| `Davidic_Dynasty_Biblical_Promises_Topology.gif` | 12-Frame Sector-Pulse Animation (GIF) | `1a4ca08bab52e0f98b7e895e15423d4725c15cf5f8c59bf66bc57c27f1ccc3b2` |
| `verify_compendium.sh` | POSIX / Linux / macOS Verification Runner | `53c72941276cd79e061dd1233f5c9e08255b8e11793bc2ec2c89b2ee6027fe53` |
| `verify_compendium.ps1` | Windows PowerShell Verification Runner | `350af26c37f5f9b85c0a07ff1ce28b42feedb84d447e63a992cc342a24bd1c39` |
| `verify_compendium.bat` | Windows Double-Click Batch Launcher | `c1086d362643de6ac034e71da8779934248cb9595a34f8de2a45d4ef75eb3bc1` |

---

## 3. Offline Verification Instructions

### Windows (File Explorer or PowerShell)
1. Extract `Davidic_Dynasty_Covenant_Compendium_Bundle-v3.zip` to a local folder.
2. Double-click **`verify_compendium.bat`** directly in File Explorer (runs `verify_compendium.ps1` with `-ExecutionPolicy Bypass`), or run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\verify_compendium.ps1
   ```

### Linux / macOS (Bash & OpenSSL)
1. Extract the archive and run the POSIX verification script:
   ```bash
   chmod +x verify_compendium.sh
   ./verify_compendium.sh
   ```
2. Or verify the Ed25519 signature and SHA-256 digests manually:
   ```bash
   openssl pkeyutl -verify -pubin -inkey SHA256SUMS.ed25519.pub -rawin -in SHA256SUMS -sigfile SHA256SUMS.ed25519.sig
   sha256sum -c SHA256SUMS
   ```

---

*Editorial Note: The documents and schematics in this compendium are formatted editorial compilations and conceptual technical diagrams. SHA-256 digests and Ed25519 signatures verify exact file byte integrity rather than external statutory or financial authority.*
