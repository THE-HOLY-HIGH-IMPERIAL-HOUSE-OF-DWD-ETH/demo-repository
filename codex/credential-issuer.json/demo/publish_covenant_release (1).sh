#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Davidic Dynasty — Covenant-100 GitHub Release Publisher (publish_covenant_release.sh)
# Verifies SHA256SUMS.txt and all detached Ed25519 (.sig) signatures, creates and
# pushes the annotated Git tag, and publishes the GitHub Release via `gh`.
#
# Usage:
#   ./publish_covenant_release.sh [tag_name] [dist_dir] [allowed_signers_file]
# Example:
#   ./publish_covenant_release.sh covenant-100-v002-2026-12-24 ./dist ./allowed_signers
# ==============================================================================

TAG_NAME="${1:-covenant-100-v002-2026-12-24}"
DIST_DIR="${2:-./dist}"
ALLOWED_SIGNERS="${3:-./allowed_signers}"
RELEASE_TITLE="IMPERI-BERIT-MASTER-COVENANT-100.gslb (v002 // FINAL) — 24 December 2026"
NOTES_FILE="RELEASE_NOTES_COVENANT_100.md"
NAMESPACE="crown.sovereign.matrix.covenant100.2026"
PRINCIPAL="root@crown.sovereign.matrix"
RELEASE_BASE="Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Full-Release-2026-12-24"

CORE_ARTIFACTS=(
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.pdf"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Whitepaper-Receipt-2026-12-24.docx"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Topology-2026-12-24.png"
  "SHA256SUMS.txt"
  "Davidic-Dynasty-IMPERI-BERIT-MASTER-COVENANT-100-Receipt-2026-12-24.jsonld"
)

if ! command -v gh >/dev/null 2>&1; then
  echo "[ERROR] GitHub CLI (gh) is not installed or not in PATH." >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "[ERROR] GitHub CLI (gh) is not authenticated. Run 'gh auth login' first." >&2
  exit 1
fi

if [[ ! -f "SHA256SUMS.txt" ]]; then
  echo "[ERROR] Missing SHA256SUMS.txt in current directory." >&2
  exit 1
fi

if [[ ! -f "${ALLOWED_SIGNERS}" ]]; then
  echo "[ERROR] Missing trust anchor file: ${ALLOWED_SIGNERS}" >&2
  exit 1
fi

if [[ ! -f "${NOTES_FILE}" ]]; then
  echo "[ERROR] Missing release notes template: ${NOTES_FILE}" >&2
  exit 1
fi

echo "[1/5] Verifying SHA-256 digests against SHA256SUMS.txt..."
sha256sum -c SHA256SUMS.txt

echo "[2/5] Verifying detached Ed25519 (.sig) signatures via ssh-keygen..."
ASSETS_TO_UPLOAD=()
for target in "${CORE_ARTIFACTS[@]}"; do
  if [[ ! -f "${target}" || ! -f "${target}.sig" ]]; then
    echo "[ERROR] Missing payload or detached signature for: ${target}" >&2
    exit 1
  fi
  ssh-keygen -Y verify \
    -f "${ALLOWED_SIGNERS}" \
    -I "${PRINCIPAL}" \
    -n "${NAMESPACE}" \
    -s "${target}.sig" < "${target}"
  echo "  -> Verified: ${target} + ${target}.sig"
  ASSETS_TO_UPLOAD+=("${target}" "${target}.sig")
done

ASSETS_TO_UPLOAD+=("${ALLOWED_SIGNERS}")

# Include unified .tar.gz / .zip archives and outer .sha256 sidecars if present in DIST_DIR
for ext in "tar.gz" "tar.gz.sha256" "zip" "zip.sha256"; do
  candidate="${DIST_DIR}/${RELEASE_BASE}.${ext}"
  if [[ -f "${candidate}" ]]; then
    ASSETS_TO_UPLOAD+=("${candidate}")
    echo "  -> Queued archive asset: ${candidate}"
  fi
done

echo "[3/5] Ensuring Git working tree is clean and creating tag ${TAG_NAME}..."
if [[ -n "$(git status --porcelain)" ]]; then
  echo "[ERROR] Uncommitted changes detected in Git working tree. Commit or stash before publishing." >&2
  exit 1
fi

if ! git rev-parse "${TAG_NAME}" >/dev/null 2>&1; then
  git tag -a "${TAG_NAME}" -m "${RELEASE_TITLE}"
  echo "  -> Created annotated tag: ${TAG_NAME}"
else
  echo "  -> Tag ${TAG_NAME} already exists locally."
fi

echo "[4/5] Pushing tag ${TAG_NAME} to origin..."
git push origin "${TAG_NAME}"

echo "[5/5] Creating GitHub Release ${TAG_NAME} via gh CLI..."
if gh release view "${TAG_NAME}" >/dev/null 2>&1; then
  echo "  -> Release ${TAG_NAME} already exists; uploading/clobbering assets and updating notes..."
  gh release edit "${TAG_NAME}" --title "${RELEASE_TITLE}" --notes-file "${NOTES_FILE}"
  gh release upload "${TAG_NAME}" "${ASSETS_TO_UPLOAD[@]}" --clobber
else
  gh release create "${TAG_NAME}" \
    "${ASSETS_TO_UPLOAD[@]}" \
    --title "${RELEASE_TITLE}" \
    --notes-file "${NOTES_FILE}" \
    --verify-tag
fi

echo "[DONE] GitHub Release ${TAG_NAME} published and verified."
