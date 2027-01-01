#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Davidic Dynasty — IMPERI-BERIT-MASTER-COVENANT-100 (v002) Release Assembler
# Collects local artifacts, verifies SHA-256 digests, generates detached Ed25519
# signatures (.sig), and packages unified .tar.gz and .zip archives + .sha256.
# ==============================================================================

SOURCE_DIR="${1:-.}"
KEY_PATH="${2:-${HOME}/.ssh/id_ed25519_crown_root}"
OUT_DIR="${3:-./dist}"
RELEASE_BASE="Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Full-Release-2026-12-24"
NAMESPACE="crown.sovereign.matrix.covenant100.2026"
PRINCIPAL="root@crown.sovereign.matrix"

ARTIFACTS=(
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.pdf"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.docx"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Topology-2026-12-24.png"
  "SHA256SUMS.txt"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld"
)

if [[ ! -f "${KEY_PATH}" ]]; then
  echo "[ERROR] Ed25519 private key not found at: ${KEY_PATH}" >&2
  echo "Usage: $0 [source_dir] [/path/to/id_ed25519_crown_root] [output_dir]" >&2
  exit 1
fi

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "${STAGE_DIR}"' EXIT

PKG_DIR="${STAGE_DIR}/${RELEASE_BASE}"
mkdir -p "${PKG_DIR}" "${OUT_DIR}"

echo "[1/5] Collecting artifacts from ${SOURCE_DIR}..."
for f in "${ARTIFACTS[@]}"; do
  if [[ ! -f "${SOURCE_DIR}/${f}" ]]; then
    echo "[ERROR] Missing required file in ${SOURCE_DIR}: ${f}" >&2
    exit 1
  fi
  cp -p "${SOURCE_DIR}/${f}" "${PKG_DIR}/${f}"
done

if [[ -f "${SOURCE_DIR}/allowed_signers" ]]; then
  cp -p "${SOURCE_DIR}/allowed_signers" "${PKG_DIR}/allowed_signers"
elif [[ -f "${KEY_PATH}.pub" ]]; then
  PUB_KEY="$(cat "${KEY_PATH}.pub")"
  printf '%s namespaces="%s" %s\n' "${PRINCIPAL}" "${NAMESPACE}" "${PUB_KEY}" > "${PKG_DIR}/allowed_signers"
fi

echo "[2/5] Verifying SHA-256 checksums..."
(
  cd "${PKG_DIR}"
  sha256sum -c SHA256SUMS.txt
)

echo "[3/5] Signing all artifacts with ssh-keygen Ed25519 (${NAMESPACE})..."
(
  cd "${PKG_DIR}"
  for f in "${ARTIFACTS[@]}"; do
    ssh-keygen -Y sign -f "${KEY_PATH}" -n "${NAMESPACE}" "${f}"
    echo "  -> Signed: ${f}.sig"
  done

  if [[ -f "allowed_signers" ]]; then
    for f in "${ARTIFACTS[@]}"; do
      ssh-keygen -Y verify -f allowed_signers -I "${PRINCIPAL}" -n "${NAMESPACE}" -s "${f}.sig" < "${f}"
    done
    echo "  -> All detached .sig signatures verified against allowed_signers."
  fi
)

echo "[4/5] Building unified .tar.gz and .zip archives..."
TAR_PATH="$(cd "${OUT_DIR}" && pwd)/${RELEASE_BASE}.tar.gz"
ZIP_PATH="$(cd "${OUT_DIR}" && pwd)/${RELEASE_BASE}.zip"

tar -czf "${TAR_PATH}" -C "${STAGE_DIR}" "${RELEASE_BASE}"
(
  cd "${STAGE_DIR}"
  zip -rq "${ZIP_PATH}" "${RELEASE_BASE}"
)

echo "[5/5] Writing outer .sha256 sidecar manifests..."
(
  cd "${OUT_DIR}"
  sha256sum "${RELEASE_BASE}.tar.gz" > "${RELEASE_BASE}.tar.gz.sha256"
  sha256sum "${RELEASE_BASE}.zip" > "${RELEASE_BASE}.zip.sha256"
)

echo "[DONE] Unified signed release packages written to ${OUT_DIR}:"
ls -lh "${OUT_DIR}/${RELEASE_BASE}"*
