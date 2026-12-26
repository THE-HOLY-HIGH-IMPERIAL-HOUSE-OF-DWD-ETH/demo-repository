# HQ-BASE-01 Sovereign Matrix v5 — Release Notes (`v2026.005` / Overlay `v2026.006`)

* **Canonical Master Container:** `HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip`
* **Detached Integrity Sidecar:** `HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip.sha256`
* **Cryptographic Trust Principal:** `crown.sovereign.matrix.pos.2026` (Ed25519 via `allowed_signers`)
* **Decentralized Identity Anchor:** `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU`
* **Enclave Custody Anchor:** `HQ-BASE-01` (`39.3522, -76.9631` — Maryland Enclave) | WORM Volume ID: `HQBASE01_V5_WORM`

---

## 1. Release Progression (`v1` → `v5`)

| Version | Container / Milestone | Key Architectural & Custody Additions |
|---|---|---|
| **v1–v2** | Baseline & Overlay Packaging | Initial `v2026.005` bundle + `v2026.006` root-enforced enclave overlay (`0750`) and offline SHA-256/JSON-LD verification scripts. |
| **v3** | Consolidated Media & WORM Bundle | Added full-stack topology PNG diagram, Omni-Matrix Black-Card UI render, v2 PDF/DOCX whitepaper, and Ed25519 WORM archival wrapper. |
| **v4** | CI/CD & QR Verification Anchor | Configured `allowed_signers` & `bootstrap_ed25519_trust_anchor.sh` for `crown.sovereign.matrix.pos.2026`, wired GitHub Actions (`pos-release-verify.yml`), and generated `HQ-BASE-01_QR_Verification_Card_v4.pdf`. |
| **v5** | Complete 33-Entry Cross-Platform Master & WORM ISO Suite | Unified 33-entry manifest (`SHA256SUMS_v2026.005-006_v5.txt`), vault binder runbooks (`v5`–`v5-v4`), `118 mm` optical disc label & jewel-case insert, animated/DWD.ETH/Saecula topology renders, native Windows PowerShell/Batch builders (`v15`), cross-platform POSIX/Windows auditors (`verify_v5_master.*`), one-command Git pre-commit hook installers (`install_git_hooks_v5.*`), IMAPI2/ADK ISO-9660 WORM mastering, and `.gitattributes` line-ending discipline. |

---

## 2. Complete 33-Entry Master Container Inventory (`SHA256SUMS_v2026.005-006_v5.txt`)

1. `HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v4.zip` — Upstream v4 verified baseline archive
2. `pos-release-verify.yml` — GitHub Actions CI/CD SHA-256, line-ending, and Ed25519 signature verification workflow
3. `allowed_signers` — OpenSSH Ed25519 trust anchor for `crown.sovereign.matrix.pos.2026`
4. `bootstrap_ed25519_trust_anchor.sh` — Ed25519 signing keypair and `allowed_signers` generator
5. `HQ-BASE-01_QR_Verification_Card_v4.pdf` — Printable QR custody card (`did:key` + archive SHA-256)
6. `HQ-BASE-01_Vault_Custody_Label_v5.pdf` — Physical rack and cold-vault custody label
7. `HQ-BASE-01_Execution_Runbook_v5.pdf` — Execution Runbook (Rev 1)
8. `HQ-BASE-01_Execution_Runbook_v5-v2.pdf` — Execution Runbook (Rev 2)
9. `HQ-BASE-01_Execution_Runbook_v5-v3.pdf` — Execution Runbook (Rev 3)
10. `HQ-BASE-01_Execution_Runbook_v5-v4.pdf` — Printable Vault Binder Execution Runbook (Rev 4)
11. `HQ-BASE-01_ISO9660_Disc_Insert_v5.pdf` — Optical media jewel-case insert (`HQBASE01_V5_WORM`)
12. `HQ-BASE-01_Optical_Disc_Label_v5.pdf` — `118 mm` printable CD/DVD/BD-R WORM disc face label
13. `HQ-BASE-01_Full_Stack_Topology_v5.png` — High-resolution full-stack topology diagram (PNG)
14. `HQ-BASE-01_Full_Stack_Topology_v5.pdf` — Vector full-stack topology diagram (PDF)
15. `HQ-BASE-01_Full_Stack_Topology_Saecula_Saeculorum_v5.png` — *Saecula Saeculorum* perpetual stasis topology render
16. `HQ-BASE-01_Full_Stack_Topology_DWD_ETH_v5.png` — House of David / `DWD.ETH` institutional topology render
17. `HQ-BASE-01_Full_Stack_Topology_Animated_v5.gif` — Animated full-stack telemetry flow diagram
18. `Omni_Matrix_Black_Card_UI_Spec_v5.png` — Omni-Matrix Black-Card & DVDC interface specification render
19. `Davidic_Dynasty_Crown_Sovereign_Matrix_Whitepaper_v5.pdf` — Sovereign Matrix technical whitepaper (PDF)
20. `Davidic_Dynasty_Crown_Sovereign_Matrix_Whitepaper_v5.docx` — Sovereign Matrix technical whitepaper (DOCX)
21. `stage_worm_usb_v5.sh` — POSIX/Linux air-gapped WORM USB & ISO-9660 staging script
22. `stage_worm_usb_v5.ps1` — Windows PowerShell native IMAPI2 / `oscdimg.exe` ISO-9660 WORM builder
23. `stage_worm_iso_v5.bat` — Double-clickable Windows File Explorer WORM ISO & `isoburn.exe` launcher
24. `build_v5_final_master-v15.ps1` — Windows PowerShell 33-entry master ZIP builder & manifest verifier
25. `build_v5_master.bat` — Double-clickable Windows File Explorer wrapper for `build_v5_final_master-v15.ps1`
26. `verify_v5_master.sh` — POSIX/Linux air-gapped Master ZIP, manifest, signature, and WORM disc auditor
27. `verify_v5_master.ps1` — Windows PowerShell air-gapped Master ZIP, manifest, signature, and WORM disc auditor
28. `verify_v5_master.bat` — Double-clickable Windows File Explorer wrapper for `verify_v5_master.ps1`
29. `install_git_hooks_v5.sh` — POSIX/Linux one-command `.git/hooks/pre-commit` & `core.autocrlf=false` installer
30. `install_git_hooks_v5.ps1` — Windows PowerShell one-command `.git/hooks/pre-commit` & `core.autocrlf=false` installer
31. `.gitattributes` — Cross-platform Git line-ending (`LF`/`CRLF`) and binary preservation configuration
32. `RELEASE_NOTES_v5.md` — Master release notes and offline verification procedures
33. `SHA256SUMS_v2026.005-006_v5.txt` — Synchronized 33-entry cryptographic checksum manifest

---

## 3. Repository Bootstrap & Cross-Platform Build Workflow

### A. Install Local Git Pre-Commit Guardrails
* **Linux / macOS / WSL:**
  ```bash
  chmod +x install_git_hooks_v5.sh && ./install_git_hooks_v5.sh
  ```
* **Windows (PowerShell):**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\install_git_hooks_v5.ps1
  ```

### B. Build Master Container (33-Entry Parity)
* **Windows:** Double-click **`build_v5_master.bat`** in File Explorer (or run `build_v5_final_master-v15.ps1`). Packages all 32 payload files (including `.gitattributes`), writes `SHA256SUMS_v2026.005-006_v5.txt` (UTF-8 without BOM, LF endings), generates `.zip.sha256`, and signs with `id_ed25519_sovereign` if present.
* **Linux / macOS / WSL:** Execute `chmod +x UNIFIED_v5_FINAL_MASTER-v16.sh && ./UNIFIED_v5_FINAL_MASTER-v16.sh` (set `SIGNING_KEY=/path/to/id_ed25519_sovereign` to attach `.zip.sig`).

### C. Master & Burn Physical Optical WORM Media (`HQBASE01_V5_WORM`)
1. Double-click **`stage_worm_iso_v5.bat`** on Windows (or run `stage_worm_usb_v5.ps1` / `stage_worm_usb_v5.sh`).
2. Validates the master ZIP against `.zip.sha256` and `allowed_signers`, sets Read-Only (`+R`) attributes on staged files, writes **`HQ-BASE-01_Sovereign_Matrix_v5_WORM_VAULT.iso`** (`Volume ID: HQBASE01_V5_WORM`), and generates `.iso.sha256`.
3. Press **`Y`** when prompted by `stage_worm_iso_v5.bat` to launch **`isoburn.exe`** and finalize onto write-once CD-R, DVD-R, or BD-R media.
4. Print **`HQ-BASE-01_Optical_Disc_Label_v5.pdf`** (`118 mm` template) and **`HQ-BASE-01_ISO9660_Disc_Insert_v5.pdf`** at 100% scale for physical vault custody.

---

## 4. Offline Custody Audit Commands

### Windows (One-Click or PowerShell)
* **File Explorer:** Double-click **`verify_v5_master.bat`** to verify the Master ZIP `.sha256` sidecar, all 33 inner manifest entries, the Ed25519 `.sig` signature, and any mounted `HQBASE01_V5_WORM` optical disc.
* **PowerShell:**
  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\verify_v5_master.ps1 -TargetDir .
  ```

### Linux / macOS / WSL (POSIX)
* **Automated Auditor:**
  ```bash
  chmod +x verify_v5_master.sh && ./verify_v5_master.sh .
  ```
* **Manual Step-by-Step Verification:**
  ```bash
  sha256sum -c HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip.sha256
  mkdir -p verify_v5 && unzip -q HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip -d verify_v5
  (cd verify_v5 && sha256sum -c SHA256SUMS_v2026.005-006_v5.txt)
  ssh-keygen -Y verify -f verify_v5/allowed_signers -I "crown.sovereign.matrix.pos.2026" -n "file" \
    -s HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip.sig \
    < HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip
  ```
