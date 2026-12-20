#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFIX="${1:-$HOME/CrownSovereignMatrixCodex/MD_Enclave_21784}"

echo "=== Supreme Imperial Crown Estate — POSIX Installer ==="
if command -v openssl >/dev/null 2>&1; then
  openssl pkeyutl -verify -pubin -inkey "$SCRIPT_DIR/sovereign-ed25519.pub"     -rawin -in "$SCRIPT_DIR/statehood-baseline-registry-manifest.json"     -sigfile "$SCRIPT_DIR/statehood-baseline-registry-manifest.json.ed25519.sig" >/dev/null
  echo "[OK] OpenSSL Ed25519 signature check passed."
fi

python3 "$SCRIPT_DIR/install_sovereign_registry.py" "$PREFIX"
