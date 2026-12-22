#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

ZIP_FILE="Davidic_Dynasty_Covenant_Compendium_Bundle-v2.zip"
ZIP_SIDECAR="${ZIP_FILE}.sha256"
MANIFEST="SHA256SUMS"
SIG_FILE="SHA256SUMS.ed25519.sig"
PUB_FILE="SHA256SUMS.ed25519.pub"
EXTRACT_DIR="verified_compendium_extracted"

compute_sha256() {
  local target="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$target" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$target" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$target" | awk '{print $NF}'
  else
    echo "ERROR: No SHA-256 utility found (sha256sum, shasum, or openssl)." >&2
    exit 1
  fi
}

echo "=== Davidic Dynasty Covenant Compendium v2 Verification ==="

# Step 1: Verify Ed25519 signature over SHA256SUMS
if [[ -f "$MANIFEST" && -f "$SIG_FILE" && -f "$PUB_FILE" ]]; then
  if command -v openssl >/dev/null 2>&1; then
    echo "[1/3] Verifying Ed25519 signature ($SIG_FILE) against $PUB_FILE..."
    openssl pkeyutl -verify -pubin -inkey "$PUB_FILE" -rawin -in "$MANIFEST" -sigfile "$SIG_FILE"
  else
    echo "ERROR: OpenSSL is required for Ed25519 signature verification." >&2
    exit 1
  fi
else
  echo "ERROR: Missing $MANIFEST, $SIG_FILE, or $PUB_FILE." >&2
  exit 1
fi

# Step 2: Verify ZIP archive if present alongside script
if [[ -f "$ZIP_FILE" ]]; then
  if [[ -f "$ZIP_SIDECAR" ]]; then
    echo "[2/3] Verifying ZIP archive checksum ($ZIP_SIDECAR)..."
    EXPECTED_ZIP="$(awk '{print $1}' "$ZIP_SIDECAR")"
    ACTUAL_ZIP="$(compute_sha256 "$ZIP_FILE")"
    if [[ "$EXPECTED_ZIP" != "$ACTUAL_ZIP" ]]; then
      echo "FAILED: $ZIP_FILE checksum mismatch! Expected $EXPECTED_ZIP, got $ACTUAL_ZIP" >&2
      exit 1
    fi
    echo "OK: $ZIP_FILE ($ACTUAL_ZIP)"
  fi
  echo "[3/3] Extracting $ZIP_FILE to ./$EXTRACT_DIR and auditing contents..."
  rm -rf "$EXTRACT_DIR"
  mkdir -p "$EXTRACT_DIR"
  unzip -q "$ZIP_FILE" -d "$EXTRACT_DIR"
  TARGET_DIR="$EXTRACT_DIR"
else
  echo "[2/3] Running inside extracted bundle directory; auditing local artifacts..."
  TARGET_DIR="."
fi

while IFS= read -r line; do
  [[ -z "$line" ]] && continue
  EXPECTED_HASH="$(echo "$line" | awk '{print $1}')"
  REL_FILE="$(echo "$line" | sed -E 's/^[0-9a-fA-F]{64}[[:space:]]+\*?//')"
  FULL_PATH="${TARGET_DIR}/${REL_FILE}"
  if [[ ! -f "$FULL_PATH" ]]; then
    echo "FAILED: Missing file $FULL_PATH" >&2
    exit 1
  fi
  ACTUAL_HASH="$(compute_sha256 "$FULL_PATH")"
  if [[ "$EXPECTED_HASH" != "$ACTUAL_HASH" ]]; then
    echo "FAILED: Checksum mismatch for $REL_FILE" >&2
    echo "  Expected: $EXPECTED_HASH" >&2
    echo "  Actual:   $ACTUAL_HASH" >&2
    exit 1
  fi
  echo "VERIFIED: $REL_FILE ($ACTUAL_HASH)"
done < "$MANIFEST"

echo "=== ALL SIGNATURES AND CHECKSUMS VERIFIED SUCCESSFULLY ==="
