#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

MANIFEST="SHA256SUMS"
SIG_FILE="SHA256SUMS.ed25519.sig"
PUB_KEY="SHA256SUMS.ed25519.pub"

echo "=================================================================="
echo " MD Enclave 21784 — Signature-Aware Release Verification (v5)"
echo "=================================================================="

if [[ ! -f "$MANIFEST" ]]; then
  echo "[FAIL] Missing $MANIFEST" >&2
  exit 1
fi

# Step 1: Verify Ed25519 signature over SHA256SUMS before checksum validation
if [[ -f "$SIG_FILE" && -f "$PUB_KEY" ]]; then
  echo "[STEP 1] Verifying Ed25519 signature ($SIG_FILE) against ($PUB_KEY)..."
  if command -v openssl >/dev/null 2>&1; then
    if openssl pkeyutl -verify -pubin -inkey "$PUB_KEY" -rawin -in "$MANIFEST" -sigfile "$SIG_FILE" >/dev/null 2>&1; then
      echo "[PASS] Ed25519 signature verified via OpenSSL."
    else
      echo "[FAIL] Ed25519 signature verification FAILED! Aborting." >&2
      exit 2
    fi
  elif command -v node >/dev/null 2>&1; then
    node -e "
      const fs = require('fs'), crypto = require('crypto');
      const ok = crypto.verify(null, fs.readFileSync('$MANIFEST'), fs.readFileSync('$PUB_KEY', 'utf8'), fs.readFileSync('$SIG_FILE'));
      if (!ok) process.exit(1);
    " && echo "[PASS] Ed25519 signature verified via Node.js." || {
      echo "[FAIL] Ed25519 signature verification FAILED! Aborting." >&2
      exit 2
    }
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c "
      from cryptography.hazmat.primitives import serialization
      pub = serialization.load_pem_public_key(open('$PUB_KEY','rb').read())
      pub.verify(open('$SIG_FILE','rb').read(), open('$MANIFEST','rb').read())
    " && echo "[PASS] Ed25519 signature verified via Python cryptography." || {
      echo "[FAIL] Ed25519 signature verification FAILED! Aborting." >&2
      exit 2
    }
  else
    echo "[FAIL] No Ed25519 verifier available (requires openssl, node, or python3 cryptography)." >&2
    exit 2
  fi
else
  echo "[FAIL] Missing $SIG_FILE or $PUB_KEY — cannot authenticate $MANIFEST." >&2
  exit 2
fi

# Step 2: Verify SHA-256 digests listed in SHA256SUMS
echo "[STEP 2] Validating SHA-256 checksums from $MANIFEST..."
sha256_file() {
  local target="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$target" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$target" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$target" | awk '{print $NF}'
  else
    echo "[FAIL] No SHA-256 tool found." >&2
    exit 3
  fi
}

while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" || "$line" =~ ^# ]] && continue
  expected="${line%%  *}"
  relpath="${line#*  }"
  if [[ ! -f "$relpath" ]]; then
    echo "[WARN] Optional artifact not present locally: $relpath"
    continue
  fi
  actual="$(sha256_file "$relpath")"
  if [[ "${actual,,}" != "${expected,,}" ]]; then
    echo "[FAIL] Checksum mismatch for $relpath: expected $expected, got $actual" >&2
    exit 4
  fi
  echo "[PASS] $relpath ($actual)"
done < "$MANIFEST"

# Step 3: Extract v3 bundle if present and verify internal SHA256SUMS
BUNDLE="MD_Enclave_21784_Complete_Release_Bundle-v3.zip"
if [[ -f "$BUNDLE" ]]; then
  EXTRACT_DIR="verified_v3_extracted"
  rm -rf "$EXTRACT_DIR"
  mkdir -p "$EXTRACT_DIR"
  if command -v unzip >/dev/null 2>&1; then
    unzip -q "$BUNDLE" -d "$EXTRACT_DIR"
  else
    python3 -m zipfile -e "$BUNDLE" "$EXTRACT_DIR"
  fi
  echo "[STEP 3] Auditing internal bundle checksums in $EXTRACT_DIR/SHA256SUMS..."
  (
    cd "$EXTRACT_DIR"
    while IFS= read -r line || [[ -n "$line" ]]; do
      [[ -z "$line" ]] && continue
      expected="${line%%  *}"
      relpath="${line#*  }"
      actual="$(sha256_file "$relpath")"
      if [[ "${actual,,}" != "${expected,,}" ]]; then
        echo "[FAIL] Internal mismatch for $relpath" >&2
        exit 5
      fi
    done < "SHA256SUMS"
  )
  echo "[PASS] All internal bundle files verified."
fi

echo "=================================================================="
echo " ALL SIGNATURE AND SHA-256 INTEGRITY CHECKS PASSED."
echo "=================================================================="
