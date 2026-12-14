# MD Enclave 21784 Complete Release Bundle (v2 — UI Embedded)

## Directory Layout
- `artifacts/` — Synced JSON-LD manifest (`hq-base-01-md21784-manifest.jsonld`), `.raw-bytes.sha256`, `.canonical-json.sha256`, and detached `.ed25519.sig`
- `keys/` — SPKI PEM public key (`sovereign-ed25519.pub`)
- `schemas/` — JSON Schema Draft 2020-12 structural validator (`hq-base-01-md21784-manifest.schema.json`)
- `diagrams/` — Infinite-resolution vector SVG topology schematic (`MD_Enclave_21784_Triple_Locked_Topology.svg`)
- `ui/` — Standalone interactive HTML/CSS 3D Black-Card interface (`MD_Enclave_21784_Omni_Matrix_Black_Card_3D_Interactive.html`) with live cursor-tilt perspective and toggleable Home-Screen / Lock-Screen modes
- `certificates/` — Verified MD Enclave 21784 Statehood Registry certificate
- `scripts/` & `.github/workflows/` — Zero-dependency Node.js verification harness and CI workflow

## Verification
```bash
node scripts/test-hq-base-01-sha256.mjs
```
