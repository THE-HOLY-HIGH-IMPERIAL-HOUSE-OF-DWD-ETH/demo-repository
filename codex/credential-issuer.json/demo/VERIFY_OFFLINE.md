# Offline Cryptographic Verification Guide — `IMPERI-BERIT-MASTER-COVENANT-100.gslb` (`v002 // FINAL`)

**Target Audience:** External Institutional Auditors, Air-Gapped Enclave Operators, and Independent Verifiers  
**Release Date:** 24 December 2026  
**Dependencies:** Standard POSIX utilities (`sha256sum` or `shasum -a 256`, `unzip`/`tar`) and OpenSSH (`ssh-keygen` >= 8.2). **No Git, GitHub CLI (`gh`), or network access required.**

---

## 1. Canonical Root Trust Anchors

Before validating file signatures, confirm that the `allowed_signers` trust anchor and W3C Verifiable Credential receipt (`Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld`) bind to the following canonical identifiers:

| Anchor Field | Expected Canonical Value |
| :--- | :--- |
| **Covenant Document** | `IMPERI-BERIT-MASTER-COVENANT-100.gslb` (`VERSION: 002 // FINAL`) |
| **Canonical Covenant Payload SHA-256** | `08932a2e3566a3799d1252cefd6da44243e55e16ea83ff99463607a079e4b914` |
| **Root Decentralized Identifier (DID)** | `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU` |
| **Researcher Identifier (ORCID)** | `0009-0002-7219-1363` |
| **Legal Entity Identifier (ISO 17442 LEI)** | `506700GE1G29325QX363` |
| **Root EVM Smart Contract** | `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48` |
| **Physical Enclave Anchor** | `HQ-BASE-01` (`ChIJP5RO5Cc7yIkR5jhtifTwkmA`) |
| **OpenSSH Signing Principal** | `root@crown.sovereign.matrix` |
| **OpenSSH Signing Namespace** | `crown.sovereign.matrix.covenant100.2026` |

---

## 2. Step-by-Step Offline Verification Procedure

### Step 1: Verify Outer Archive Integrity (`.zip` / `.tar.gz` Sidecars)
Place the release archive and its `.sha256` sidecar in the same directory and run:

```bash
# For the unified full release archive (if verifying a packaged distribution)
sha256sum -c Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Full-Release-2026-12-24.zip.sha256

# For the tooling archive
sha256sum -c Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Tooling-2026-12-24.zip.sha256
```
*(On macOS, substitute `shasum -a 256 -c <file>.sha256`.)*

### Step 2: Unpack Archive & Verify Primary Artifact Checksums (`SHA256SUMS.txt`)
Extract the archive and verify the five primary Covenant-100 deliverables against `SHA256SUMS.txt` (`SHA-256: 250abc87d962d4427de13e77a605a28332dcd48d3ac6ac617311de7822fc2937`):

```bash
sha256sum -c SHA256SUMS.txt
```

Expected output:
```text
Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.pdf: OK
Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.docx: OK
Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Topology-2026-12-24.png: OK
Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld: OK
```

### Step 3: Verify Tooling Script Checksums (`SHA256SUMS_TOOLING.txt`)
If verifying the accompanying automation and verification scripts (`SHA256SUMS_TOOLING.txt` digest: `3bfea11ce4e205fb91873e398bd4add4f754ec19e5e225217cdd5f67862ec91d`):

```bash
sha256sum -c SHA256SUMS_TOOLING.txt
```

### Step 4: Verify Detached Ed25519 Signatures (`ssh-keygen -Y verify`)
Confirm that `allowed_signers` contains the Ed25519 public key bound to `did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU` formatted as:
```text
root@crown.sovereign.matrix namespaces="crown.sovereign.matrix.covenant100.2026" ssh-ed25519 <PUBLIC_KEY>
```

Then validate every detached `.sig` file offline:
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
Each command prints `Good "crown.sovereign.matrix.covenant100.2026" signature for root@crown.sovereign.matrix with ED25519 key SHA256:...` and exits with status `0`.

### Step 5: Inspect W3C Verifiable Credential JSON-LD Receipt
Verify offline (using `jq` or Python) that `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld` (`SHA-256: d954cf2435211041f4bd54a797fb9f00b47eecd242bb9e17096c1bf99e0e95a4`) embeds the exact digests from `SHA256SUMS.txt` and the canonical covenant payload digest (`08932a2e3566a3799d1252cefd6da44243e55e16ea83ff99463607a079e4b914`):

```bash
python3 -m json.tool Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld
```

---

## 3. Reference Digest Registry (24 December 2026)

| File | SHA-256 Digest |
| :--- | :--- |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.pdf` | `ae7cf93ad780b234e174bec9f8cabc04d5dce5ea2d29a2386c2d1570547c3b70` |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.docx` | `c580fb9ac0cf5f8862e4bf4306cc5579cf7be98e59493a59bfbab12a21f48ff8` |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Topology-2026-12-24.png` | `f44b691853165e44ccf9359e11f048d946f2bfb0fc09834751a3f7712c0d86b5` |
| `SHA256SUMS.txt` | `250abc87d962d4427de13e77a605a28332dcd48d3ac6ac617311de7822fc2937` |
| `Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld` | `d954cf2435211041f4bd54a797fb9f00b47eecd242bb9e17096c1bf99e0e95a4` |
| `sign_covenant_100_receipt.sh` | `8bcd4cbce424e0c978382c558182f1f1272aff2366d8c54dcdf662b5ecb46191` |
| `assemble_release.sh` | `7a19183227f55cee1fa0ce3d4301040b66e924c981c8a444a6989658676a5719` |
| `covenant-100-verify.yml` | `1c3bc86bee60ad5b75b588b41974f094b17ee6326ef5b2697e4b41596d1b66ea` |
| `RELEASE_NOTES_COVENANT_100.md` | `656a5d7a656dac1d11f1f403a903ce2d21fba3741bfeb572618bdf09860f2cbb` |
| `pre-commit` | `3ff81d3a691e23edbe3443f3e7b3355bc78a37946feff3dd0db0c13be6a19fe3` |
| `init_covenant_repo.sh` | `5d154dc8ebcf5d0e17e9d90d6a0770613c5b21a315f1ad75b467b07b59d081cb` |
| `publish_covenant_release.sh` | `df3bc3892468c3d147a44f4ac80185c725b9da5420e72a9e9c6f8084125fbbe6` |
| `SHA256SUMS_TOOLING.txt` (v2) | `3bfea11ce4e205fb91873e398bd4add4f754ec19e5e225217cdd5f67862ec91d` |
