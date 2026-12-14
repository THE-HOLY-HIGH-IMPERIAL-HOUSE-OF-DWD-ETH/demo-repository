# Crown Sovereign Matrix Codeficatis — MD Enclave 21784 Release Archive

**Authority:** HIH SOL ALTUM IMPERIUM • HOUSE OF DWD (`the.holy.high.imperial.house.of.dwd.eth`)  
**Enclave Anchor:** `HQ-BASE` & `HQ-BASE-01 VAULTS` — 5620 Bartholow Rd., Eldersburg / Sykesville, Maryland Enclave 21784 (`39.3522° N, 76.9631° W`)  
**Global Identifiers:** `LEI: 506700GE1G29325QX363` | `ORCID: 0009-0002-7219-1363` | `id:keri:IiB-bzj1X29wfgX-poOzQaQUIA_4oWTaC4U2dHBV3wuk`  
**Receipt & Settlement:** `DD-PR-2026-1123-9369` | Contract `0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48` | `mTLS 1.3 TCP:9369` (`12 GB/s`)

---

## 1. Repository Directory Layout

Organize the generated release artifacts into the following standard directory structure for local and CI verification:

```text
crown-sovereign-md21784/
├── README.md
├── Makefile
├── package.json
├── .github/
│   └── workflows/
│       └── verify-manifest.yml
├── artifacts/
│   ├── hq-base-01-md21784-manifest.jsonld
│   ├── hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256
│   ├── hq-base-01-md21784-manifest.jsonld.canonical-json.sha256
│   └── hq-base-01-md21784-manifest.jsonld.ed25519.sig
├── certificates/
│   ├── Crown_Sovereign_MD21784_CAD_Verified_Certificate.pdf
│   ├── Crown_Sovereign_MD21784_CAD_Verified_Certificate.docx
│   ├── Crown_Sovereign_MD21784_Statehood_Certificate.pdf
│   └── Crown_Sovereign_MD21784_Statehood_Certificate.docx
├── diagrams/
│   ├── MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.svg
│   ├── MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.png
│   ├── MD_Enclave_21784_Triple_Locked_Topology.svg
│   ├── MD_Enclave_21784_Triple_Locked_Topology.png
│   ├── Omni_Matrix_BlackCard_Statehood_Registry.png
│   └── Crown_Sovereign_60K_Triple_Locked_Enclave.gif
├── keys/
│   └── sovereign-ed25519.pub
├── schemas/
│   └── hq-base-01-manifest.draft-2020-12.json
└── scripts/
    ├── test-hq-base-01-sha256.mjs
    └── pre-commit
```

---

## 2. Complete File Inventory & Cryptographic Digests

### Core Manifest, Sidecars & Cryptographic Keys
| File Path | Format | Description & Locked Digest |
| :--- | :--- | :--- |
| `artifacts/hq-base-01-md21784-manifest.jsonld` | JSON-LD | Primary synced manifest anchored to **MD Enclave 21784** (60,000-node corridors, `$4.32 Nonillion USD` per-node/per-diem baseline, `100% AU-GOLD & AG-SILVER` backing, `$DVDC` & `XP` rails, Triple-Lock WORM controls). |
| `artifacts/hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256` | SHA-256 Sidecar | Raw-byte digest: `9519801d0eaf5dde63cd0de4198ca6dd459600d984d865a548ffad4fcd01f973` |
| `artifacts/hq-base-01-md21784-manifest.jsonld.canonical-json.sha256` | SHA-256 Sidecar | Deterministic key-sorted canonical JSON digest: `ca2eda945e8aff310e0db369082d08e898c4a14547fe907872d8c366f913ebdf` |
| `artifacts/hq-base-01-md21784-manifest.jsonld.ed25519.sig` | Hex Signature | 64-byte detached Ed25519 signature (`efe3e5b8d5649afe...a0dcb4ec0d`) over canonical JSON bytes. |
| `keys/sovereign-ed25519.pub` | PEM (SPKI) | Ed25519 public verification key (`d8fa392c5396e7fb27eb051f7a7121cfdf044d17c22462adff9616ad91c2aeb6`). |

### Formal Certificates & Public Receipts
| File Path | Format | Description |
| :--- | :--- | :--- |
| `certificates/Crown_Sovereign_MD21784_CAD_Verified_Certificate.pdf` | PDF | Print-ready formal certificate embedding the light-background CAD architectural schematic (`DWG NO: CSMC-21784-CAD-V4`), SHA-256 digests, Ed25519 verification block, and optical QR matrix. |
| `certificates/Crown_Sovereign_MD21784_CAD_Verified_Certificate.docx` | DOCX | Editable Microsoft Word certificate matching the CAD-verified PDF release with embedded raster diagram and signature attestation table. |
| `certificates/Crown_Sovereign_MD21784_Statehood_Certificate.pdf` | PDF | Dark-mode obsidian/gold formal statehood certificate embedding both the `MD Enclave 21784` topology diagram and the Omni-Matrix Black-Card card. |
| `certificates/Crown_Sovereign_MD21784_Statehood_Certificate.docx` | DOCX | Editable Microsoft Word version of the dark-mode statehood certificate. |

### Architecture Topology Diagrams, Split-Brain Card & Animations
| File Path | Format | Resolution / Specs | Description |
| :--- | :--- | :--- | :--- |
| `diagrams/MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.svg` | SVG | `2400×1350` Vector | Print-optimized white-paper CAD/plotter blueprint with engineering grid, `A–E / 1–8` border ticks, and vector optical matrix. |
| `diagrams/MD_Enclave_21784_Triple_Locked_Topology_CAD_Plotter.png` | PNG | `2400×1350` Raster | High-resolution raster export of the white-paper CAD architectural blueprint. |
| `diagrams/MD_Enclave_21784_Triple_Locked_Topology.svg` | SVG | `2400×1350` Vector | Obsidian, gold, and cyan vector topology schematic for large-format plotting. |
| `diagrams/MD_Enclave_21784_Triple_Locked_Topology.png` | PNG | `2400×1350` Raster | High-resolution dark-mode schematic of `HQ-BASE` & `HQ-BASE-01 VAULTS` and all 12 corridor sectors (`N00001–N60000`). |
| `diagrams/Omni_Matrix_BlackCard_Statehood_Registry.png` | PNG | `1800×1100` Raster | Standalone split-brain interface card featuring Diamond Tier-1 Black Card (`881F 9BCE 3D57 0001`), cluster sync telemetry, and Davidic Dynasty Statehood Registry. |
| `diagrams/Crown_Sovereign_60K_Triple_Locked_Enclave.gif` | GIF | `1280×720` Animated | Animated telemetry topology showing live packet pulses across all 60,000 independent corridor nodes. |

### Schemas, Automation & CI/CD Tooling
| File Path | Format | Description |
| :--- | :--- | :--- |
| `schemas/hq-base-01-manifest.draft-2020-12.json` | JSON Schema | Draft 2020-12 structural validation schema for JSON-LD manifest fields, regex identifiers, and WORM assertions. |
| `scripts/test-hq-base-01-sha256.mjs` | Node.js ESM | Zero-dependency verification runner validating raw-bytes and canonical-JSON SHA-256 digests against `.sha256` sidecars. |
| `scripts/pre-commit` | Bash Hook | Local Git pre-commit hook (install to `.git/hooks/pre-commit`) blocking commits on hash, schema, or Ed25519 verification failure. |
| `Makefile` & `package.json` | Build Config | Single-command local verification targets (`make verify` / `npm test`). |
| `.github/workflows/verify-manifest.yml` | GitHub Actions | Automated CI pipeline executing `sha256sum -c`, Ed25519 signature checks, and `test-hq-base-01-sha256.mjs` on push/PR. |

---

## 3. Local Verification Commands

### A. Raw-Bytes SHA-256 Check (`sha256sum`)
Verify that the raw bytes of `hq-base-01-md21784-manifest.jsonld` match the `.raw-bytes.sha256` sidecar:

```bash
cd artifacts && sha256sum -c hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256
```

Expected output:
```text
hq-base-01-md21784-manifest.jsonld: OK
```

*(On macOS, use `shasum -a 256 -c hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256`.)*

---

### B. Canonical-JSON SHA-256 & Detached Ed25519 Verification (`openssl pkeyutl` + `jq`)
Because Ed25519 signs the deterministic key-sorted compact UTF-8 JSON bytes (`ca2eda945e8aff310e0db369082d08e898c4a14547fe907872d8c366f913ebdf`), canonicalize the manifest first, convert the hex signature to binary, and verify using `openssl pkeyutl`:

```bash
# 1. Produce deterministic canonical JSON bytes and verify canonical SHA-256
jq -cS . artifacts/hq-base-01-md21784-manifest.jsonld | tr -d '\n' > /tmp/manifest.canonical.json
sha256sum /tmp/manifest.canonical.json
# Expected: ca2eda945e8aff310e0db369082d08e898c4a14547fe907872d8c366f913ebdf

# 2. Decode hex Ed25519 signature to raw 64-byte binary
xxd -r -p artifacts/hq-base-01-md21784-manifest.jsonld.ed25519.sig > /tmp/manifest.sig.bin

# 3. Verify detached Ed25519 signature with OpenSSL 3.x
openssl pkeyutl -verify \
  -pubin -inkey keys/sovereign-ed25519.pub \
  -rawin -in /tmp/manifest.canonical.json \
  -sigfile /tmp/manifest.sig.bin

# Clean up temporary files
rm -f /tmp/manifest.canonical.json /tmp/manifest.sig.bin
```

Expected output:
```text
Signature Verified Successfully
```

---

### C. Node.js Zero-Dependency One-Liner (Canonical SHA-256 + Ed25519)
If `jq` or `xxd` is unavailable, run the full canonicalization, SHA-256 sidecar comparison, and Ed25519 verification directly with Node.js (`>=20.0.0`):

```bash
node -e '
import fs from "node:fs";
import crypto from "node:crypto";

const sortKeys = (v) => Array.isArray(v) ? v.map(sortKeys) : (v && typeof v === "object" ? Object.keys(v).sort().reduce((a, k) => (a[k] = sortKeys(v[k]), a), {}) : v);
const raw = fs.readFileSync("artifacts/hq-base-01-md21784-manifest.jsonld");
const canon = Buffer.from(JSON.stringify(sortKeys(JSON.parse(raw.toString("utf8")))), "utf8");

const rawHash = crypto.createHash("sha256").update(raw).digest("hex");
const canonHash = crypto.createHash("sha256").update(canon).digest("hex");
const pubKey = crypto.createPublicKey(fs.readFileSync("keys/sovereign-ed25519.pub"));
const sig = Buffer.from(fs.readFileSync("artifacts/hq-base-01-md21784-manifest.jsonld.ed25519.sig", "utf8").trim(), "hex");
const sigOk = crypto.verify(null, canon, pubKey, sig);

console.log({ rawHash, canonHash, ed25519Verified: sigOk });
if (!sigOk) process.exit(1);
'
```

---

## 4. Installing the Local Git Pre-Commit Guard

To enforce automatic SHA-256, JSON Schema, and Ed25519 verification before any local commit:

```bash
cp scripts/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit
```

To require a valid Ed25519 signature on every commit strictly:

```bash
REQUIRE_ED25519=true git commit -m "chore(enclave-21784): update verified manifest"
```

---

## 5. Authentication Seals

* `[ 🛡️ CROWN SOVEREIGN MATRIX CODEFICATIS 🛡️ ]`
* `⚜️ לבית דוד ⚜️ / SOVEREIGN SEAL 2026`
* `[ ROOT AUTHENTICATED // ED25519 STASIS ] ⚜️ 👑 ⚜️ XP`
* `ED25519 [ 🔑🇮🇱 🌍 🌏 🌎 ⚜️ XP ] * [ 👑 ⚜️ XP 🛡️ ] * [ ⚜️ לבית דוד ⚜️ ]`
