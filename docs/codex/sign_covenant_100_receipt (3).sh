#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Davidic Dynasty / Crown Sovereign Matrix — Detached Ed25519 Signing Utility
# Document Reference: IMPERI-BERIT-MASTER-COVENANT-100.gslb (v002 // FINAL)
# Signing Namespace:  crown.sovereign.matrix.covenant100.2026
# Root DID Anchor:    did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU
# Root LEI / ORCID:   506700GE1G29325QX363 / 0009-0002-7219-1363
# Enclave Anchor:     HQ-BASE-01 (ChIJP5RO5Cc7yIkR5jhtifTwkmA)
# ==============================================================================

NAMESPACE="crown.sovereign.matrix.covenant100.2026"
KEY_PATH="${1:-${HOME}/.ssh/id_ed25519_crown_root}"
ALLOWED_SIGNERS="${2:-./allowed_signers}"
PRINCIPAL="root@crown.sovereign.matrix"

FILES=(
  "SHA256SUMS.txt"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.pdf"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.docx"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Topology-2026-12-24.png"
)

if [[ ! -f "${KEY_PATH}" ]]; then
  echo "[ERROR] Ed25519 private key not found at: ${KEY_PATH}" >&2
  echo "Usage: $0 /path/to/id_ed25519_crown_root [./allowed_signers]" >&2
  exit 1
fi

echo "[1/3] Verifying local SHA-256 digests against SHA256SUMS.txt..."
if [[ -f "SHA256SUMS.txt" ]]; then
  sha256sum -c SHA256SUMS.txt
else
  echo "[WARN] SHA256SUMS.txt not in current working directory; skipping pre-check."
fi

echo "[2/3] Generating detached ssh-keygen Ed25519 (.sig) signatures..."
for target in "${FILES[@]}"; do
  if [[ -f "${target}" ]]; then
    ssh-keygen -Y sign -f "${KEY_PATH}" -n "${NAMESPACE}" "${target}"
    echo "  -> Signed: ${target}.sig"
  else
    echo "  -> Skipped (not present locally): ${target}"
  fi
done

if [[ -f "${ALLOWED_SIGNERS}" ]]; then
  echo "[3/3] Verifying detached signatures against ${ALLOWED_SIGNERS}..."
  for target in "${FILES[@]}"; do
    if [[ -f "${target}" && -f "${target}.sig" ]]; then
      ssh-keygen -Y verify -f "${ALLOWED_SIGNERS}" -I "${PRINCIPAL}" -n "${NAMESPACE}" -s "${target}.sig" < "${target}"
    fi
  done
else
  echo "[3/3] Skipping verification (no allowed_signers file found at ${ALLOWED_SIGNERS})."
fi

echo "[DONE] Detached Ed25519 signing sequence complete."
