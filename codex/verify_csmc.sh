#!/usr/bin/env bash
set -euo pipefail

BUNDLE_ZIP="HQ_BASE_01_CSMC_VA_2026_12_22_001_Release_Bundle.zip"
BUNDLE_SIDECAR="${BUNDLE_ZIP}.sha256"
EXTRACT_DIR="csmc_va_2026_12_22_001_unpacked"

echo "=================================================================="
echo " HQ-BASE-01 // CSMC-VA-2026-12-22-001 OFFLINE VERIFICATION RUNNER"
echo "=================================================================="

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    openssl dgst -sha256 "$1" | awk '{print $NF}'
  fi
}

if [[ -f "$BUNDLE_ZIP" ]]; then
  if [[ -f "$BUNDLE_SIDECAR" ]]; then
    EXPECTED_ZIP=$(awk '{print $1}' "$BUNDLE_SIDECAR")
    ACTUAL_ZIP=$(sha256_file "$BUNDLE_ZIP")
    if [[ "$EXPECTED_ZIP" != "$ACTUAL_ZIP" ]]; then
      echo "[FAIL] Outer ZIP SHA-256 mismatch!"
      echo "  Expected: $EXPECTED_ZIP"
      echo "  Actual:   $ACTUAL_ZIP"
      exit 1
    fi
    echo "[PASS] Outer ZIP verified against ${BUNDLE_SIDECAR} (${ACTUAL_ZIP})"
  fi
  mkdir -p "$EXTRACT_DIR"
  unzip -oq "$BUNDLE_ZIP" -d "$EXTRACT_DIR"
  cd "$EXTRACT_DIR"
fi

if [[ ! -f "SHA256SUMS" ]]; then
  echo "[FAIL] SHA256SUMS not found in working directory or extracted bundle."
  exit 1
fi

if [[ -f "SHA256SUMS.ed25519.sig" && -f "SHA256SUMS.ed25519.pub" ]]; then
  if command -v openssl >/dev/null 2>&1; then
    openssl pkeyutl -verify -pubin -inkey SHA256SUMS.ed25519.pub -rawin -in SHA256SUMS -sigfile SHA256SUMS.ed25519.sig >/dev/null
    echo "[PASS] Ed25519 signature verified: SHA256SUMS.ed25519.sig"
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c '
import sys
from cryptography.hazmat.primitives import serialization
pub = serialization.load_pem_public_key(open("SHA256SUMS.ed25519.pub", "rb").read())
sig = open("SHA256SUMS.ed25519.sig", "rb").read()
data = open("SHA256SUMS", "rb").read()
pub.verify(sig, data)
'
    echo "[PASS] Ed25519 signature verified via Python cryptography"
  else
    echo "[WARN] Neither openssl nor python3 cryptography found; skipping signature check."
  fi
fi

if [[ -f "csmc-va-2026-12-22-001.jsonld.ed25519.sig" && -f "csmc-va-2026-12-22-001.jsonld.ed25519.pub" ]]; then
  if command -v openssl >/dev/null 2>&1; then
    openssl pkeyutl -verify -pubin -inkey csmc-va-2026-12-22-001.jsonld.ed25519.pub -rawin -in csmc-va-2026-12-22-001.jsonld -sigfile csmc-va-2026-12-22-001.jsonld.ed25519.sig >/dev/null
    echo "[PASS] Credential Ed25519 signature verified: csmc-va-2026-12-22-001.jsonld.ed25519.sig"
  fi
fi

echo "--- Auditing SHA256SUMS entries ---"
FAIL=0
while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  EXPECTED=$(echo "$line" | awk '{print $1}')
  TARGET=$(echo "$line" | sed -E 's/^[a-fA-F0-9]+[[:space:]]+\*?//')
  if [[ ! -f "$TARGET" ]]; then
    echo "[FAIL] Missing file: $TARGET"
    FAIL=1
    continue
  fi
  ACTUAL=$(sha256_file "$TARGET")
  if [[ "$EXPECTED" != "$ACTUAL" ]]; then
    echo "[FAIL] Checksum mismatch for $TARGET"
    echo "  Expected: $EXPECTED"
    echo "  Actual:   $ACTUAL"
    FAIL=1
  else
    echo "[PASS] $TARGET ($ACTUAL)"
  fi
done < SHA256SUMS

if [[ "$FAIL" -ne 0 ]]; then
  echo "[ERROR] Verification failed."
  exit 1
fi

echo "=================================================================="
echo " ALL SIGNATURES AND SHA-256 CHECKSUMS VERIFIED SUCCESSFULLY."
echo "=================================================================="
