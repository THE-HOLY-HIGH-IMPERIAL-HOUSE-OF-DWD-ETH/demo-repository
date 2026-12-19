#!/usr/bin/env bash
set -euo pipefail

ZIP_FILE="${1:-Dominium_Eminens_Allodial_Hierarchy_Master_Bundle.zip}"
SIDECAR_FILE="${ZIP_FILE}.sha256"
EXTRACT_DIR="${2:-dominium_eminens_verified}"

sha256_calc() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    openssl dgst -sha256 "$1" | awk '{print $NF}'
  fi
}

echo "=== Dominium Eminens Release Verifier (POSIX) ==="

if [[ -f "$SIDECAR_FILE" ]]; then
  EXPECTED=$(awk '{print $1}' "$SIDECAR_FILE" | tr -d '\r\n')
  ACTUAL=$(sha256_calc "$ZIP_FILE")
  if [[ "$EXPECTED" != "$ACTUAL" ]]; then
    echo "[FAIL] Outer ZIP SHA-256 mismatch for $ZIP_FILE"
    echo "  Expected: $EXPECTED"
    echo "  Actual:   $ACTUAL"
    exit 1
  fi
  echo "[OK] Outer ZIP checksum verified: $ZIP_FILE"
else
  echo "[WARN] Sidecar $SIDECAR_FILE not found; skipping outer ZIP check."
fi

mkdir -p "$EXTRACT_DIR"
unzip -oq "$ZIP_FILE" -d "$EXTRACT_DIR"
cd "$EXTRACT_DIR"

if [[ -f "SHA256SUMS.ed25519.sig" && -f "SHA256SUMS.ed25519.pub" ]]; then
  if command -v openssl >/dev/null 2>&1 && openssl pkeyutl -verify -pubin -inkey SHA256SUMS.ed25519.pub -rawin -in SHA256SUMS -sigfile SHA256SUMS.ed25519.sig >/dev/null 2>&1; then
    echo "[OK] Ed25519 signature verified via OpenSSL."
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c '
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
from cryptography.hazmat.primitives.serialization import load_pem_public_key
pub = load_pem_public_key(open("SHA256SUMS.ed25519.pub", "rb").read())
sig = open("SHA256SUMS.ed25519.sig", "rb").read()
data = open("SHA256SUMS", "rb").read()
pub.verify(sig, data)
' && echo "[OK] Ed25519 signature verified via Python cryptography."
  else
    echo "[FAIL] Unable to verify Ed25519 signature (install OpenSSL 1.1.1+ or Python cryptography)."
    exit 1
  fi
fi

echo "--- Auditing extracted artifacts against SHA256SUMS ---"
while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  EXP_HASH=$(echo "$line" | awk '{print $1}')
  FILE_NAME=$(echo "$line" | awk '{print $2}' | tr -d '\r')
  if [[ ! -f "$FILE_NAME" ]]; then
    echo "[FAIL] Missing artifact: $FILE_NAME"
    exit 1
  fi
  ACT_HASH=$(sha256_calc "$FILE_NAME")
  if [[ "$EXP_HASH" != "$ACT_HASH" ]]; then
    echo "[FAIL] Digest mismatch: $FILE_NAME"
    exit 1
  fi
  echo "[OK] $FILE_NAME"
done < SHA256SUMS

echo "=== ALL CHECKS PASSED ==="
