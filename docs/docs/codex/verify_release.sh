#!/usr/bin/env bash
set -euo pipefail

# Cross-platform verification & extraction script for MD Enclave 21784 Release Bundle
# Supports Linux (sha256sum) and macOS/BSD (shasum -a 256)

compute_sha256() {
  local file="$1"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file" | awk '{print $1}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$file" | awk '{print $NF}'
  else
    echo "ERROR: No SHA-256 utility found (install sha256sum, shasum, or openssl)." >&2
    exit 1
  fi
}

MANIFEST_FILE="${1:-SHA256SUMS}"
EXTRACT_DIR="${2:-./md_enclave_21784_verified}"

if [[ ! -f "$MANIFEST_FILE" ]]; then
  echo "ERROR: Checksum manifest '$MANIFEST_FILE' not found in $(pwd)." >&2
  exit 1
fi

echo "==> Verifying checksums listed in $MANIFEST_FILE..."
verified_count=0
while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" || "$line" =~ ^# ]] && continue
  expected_hash="$(printf '%s' "$line" | awk '{print $1}')"
  target_file="$(printf '%s' "$line" | sed -E 's/^[0-9a-fA-F]{64}[[:space:]]+\*?//')"

  if [[ ! -f "$target_file" ]]; then
    echo "SKIP: $target_file (not present in current directory)"
    continue
  fi

  actual_hash="$(compute_sha256 "$target_file")"
  if [[ "${actual_hash,,}" != "${expected_hash,,}" ]]; then
    echo "FAIL: $target_file" >&2
    echo "  Expected: $expected_hash" >&2
    echo "  Actual:   $actual_hash" >&2
    exit 1
  fi
  echo "OK:   $target_file ($actual_hash)"
  verified_count=$((verified_count + 1))
done < "$MANIFEST_FILE"

if [[ "$verified_count" -eq 0 ]]; then
  echo "ERROR: No matching files from $MANIFEST_FILE were found to verify." >&2
  exit 1
fi

# Extract v3 or v2 release bundle if present
BUNDLE_ZIP=""
if [[ -f "MD_Enclave_21784_Complete_Release_Bundle-v3.zip" ]]; then
  BUNDLE_ZIP="MD_Enclave_21784_Complete_Release_Bundle-v3.zip"
elif [[ -f "MD_Enclave_21784_Complete_Release_Bundle-v2.zip" ]]; then
  BUNDLE_ZIP="MD_Enclave_21784_Complete_Release_Bundle-v2.zip"
fi

if [[ -n "$BUNDLE_ZIP" ]]; then
  echo "==> Extracting $BUNDLE_ZIP into $EXTRACT_DIR..."
  rm -rf "$EXTRACT_DIR"
  mkdir -p "$EXTRACT_DIR"
  if command -v unzip >/dev/null 2>&1; then
    unzip -q "$BUNDLE_ZIP" -d "$EXTRACT_DIR"
  elif command -v python3 >/dev/null 2>&1; then
    python3 -m zipfile -e "$BUNDLE_ZIP" "$EXTRACT_DIR"
  else
    echo "ERROR: Neither unzip nor python3 is available to extract $BUNDLE_ZIP." >&2
    exit 1
  fi

  if [[ -f "$EXTRACT_DIR/SHA256SUMS" ]]; then
    echo "==> Verifying internal bundle SHA256SUMS..."
    (
      cd "$EXTRACT_DIR"
      while IFS= read -r iline || [[ -n "$iline" ]]; do
        [[ -z "$iline" ]] && continue
        ehash="$(printf '%s' "$iline" | awk '{print $1}')"
        ifile="$(printf '%s' "$iline" | sed -E 's/^[0-9a-fA-F]{64}[[:space:]]+\*?//')"
        ahash="$(compute_sha256 "$ifile")"
        if [[ "${ahash,,}" != "${ehash,,}" ]]; then
          echo "FAIL (internal): $ifile" >&2
          exit 1
        fi
      done < "SHA256SUMS"
    )
    echo "OK:   All internal bundle files verified against internal SHA256SUMS."
  fi
fi

echo "==> Verification complete ($verified_count top-level artifact(s) verified)."
