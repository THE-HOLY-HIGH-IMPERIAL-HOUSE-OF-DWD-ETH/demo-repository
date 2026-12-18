# HQ-BASE-01 — MD Enclave 21784 Complete Verification & Release Bundle

## Directory Layout
- `artifacts/hq-base-01-md21784-manifest.jsonld` — Synced JSON-LD manifest anchored to MD Enclave 21784
- `artifacts/hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256` — Raw-bytes SHA-256 sidecar (`edfd6dade92ed4a2261409271e012e837e1e7fc8d519cc9c33c7e2746bd31887`)
- `artifacts/hq-base-01-md21784-manifest.jsonld.canonical-json.sha256` — Canonical-JSON SHA-256 sidecar (`f9d3ad17def1523b2f15c5384eb4b78f4caef77ceeaa157f7b61be8ec936e929`)
- `artifacts/hq-base-01-md21784-manifest.jsonld.ed25519.sig` — Detached Ed25519 signature over canonical JSON bytes
- `keys/sovereign-ed25519.pub` — Paired Ed25519 SPKI PEM public key (`7f8233276ef3d8dcc63697795bef4950fb6f94a3393938ec8bf503fb2fee0709`)
- `schemas/hq-base-01-md21784-manifest.schema.json` — JSON Schema Draft 2020-12 structural validator
- `scripts/test-hq-base-01-sha256.mjs` — Zero-dependency Node.js verification harness
- `diagrams/` — High-resolution PNG, CAD Plotter PNG, Vector SVG topology schematics & Omni-Matrix Black-Card
- `certificates/` — Formal PDF and DOCX certificates embedding the CAD schematic and cryptographic proofs
- `.github/workflows/verify-manifest.yml` — Automated CI verification workflow
- `Makefile`, `package.json`, `install-hooks.sh` — Local verification and Git pre-commit guard utilities

## Local Verification Commands
```bash
# 1. Verify raw-bytes SHA-256 sidecar
(cd artifacts && sha256sum -c hq-base-01-md21784-manifest.jsonld.raw-bytes.sha256)

# 2. Run full schema, dual SHA-256, and Ed25519 verification suite
node scripts/test-hq-base-01-sha256.mjs
```
