#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Davidic Dynasty Covenant Compendium v3 Verification ==="

if [ -f "SHA256SUMS.ed25519.sig" ] && [ -f "SHA256SUMS.ed25519.pub" ] && [ -f "SHA256SUMS" ]; then
  if command -v openssl >/dev/null 2>&1; then
    openssl pkeyutl -verify -pubin -inkey SHA256SUMS.ed25519.pub -rawin -in SHA256SUMS -sigfile SHA256SUMS.ed25519.sig
    echo "[OK] Detached Ed25519 signature verified against SHA256SUMS."
  else
    echo "[WARN] OpenSSL not installed; skipping Ed25519 signature check."
  fi
fi

if [ -f "SHA256SUMS" ]; then
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum -c SHA256SUMS
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 -c SHA256SUMS
  else
    echo "[ERROR] Neither sha256sum nor shasum is available." >&2
    exit 1
  fi
  echo "[OK] All SHA256SUMS digests verified."
fi
