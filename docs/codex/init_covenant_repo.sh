#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Davidic Dynasty — Covenant-100 Repository Bootstrapper (init_covenant_repo.sh)
# Installs .github/workflows/covenant-100-verify.yml, .git/hooks/pre-commit,
# allowed_signers, and RELEASE_NOTES_COVENANT_100.md into a local Git repository.
#
# Usage:
#   ./init_covenant_repo.sh [repo_dir] [downloads_dir] [ed25519_pubkey_path]
# ==============================================================================

REPO_DIR="${1:-.}"
DOWNLOADS_DIR="${2:-.}"
PUBKEY_PATH="${3:-${HOME}/.ssh/id_ed25519_crown_root.pub}"

NAMESPACE="crown.sovereign.matrix.covenant100.2026"
PRINCIPAL="root@crown.sovereign.matrix"

if [[ ! -d "${REPO_DIR}/.git" ]]; then
  echo "[ERROR] Target directory is not a Git repository (missing .git): ${REPO_DIR}" >&2
  echo "Initialize with 'git init' first, then re-run: $0 ${REPO_DIR} ${DOWNLOADS_DIR} ${PUBKEY_PATH}" >&2
  exit 1
fi

REPO_ABS="$(cd "${REPO_DIR}" && pwd)"
DL_ABS="$(cd "${DOWNLOADS_DIR}" && pwd)"

echo "[1/5] Verifying tooling digests against SHA256SUMS_TOOLING.txt (if present)..."
if [[ -f "${DL_ABS}/SHA256SUMS_TOOLING.txt" ]]; then
  (
    cd "${DL_ABS}"
    sha256sum -c SHA256SUMS_TOOLING.txt
  )
else
  echo "  -> SHA256SUMS_TOOLING.txt not found in ${DL_ABS}; proceeding with direct file checks."
fi

REQUIRED_TOOLING=(
  "covenant-100-verify.yml"
  "pre-commit"
  "RELEASE_NOTES_COVENANT_100.md"
)

for f in "${REQUIRED_TOOLING[@]}"; do
  if [[ ! -f "${DL_ABS}/${f}" ]]; then
    echo "[ERROR] Missing required tooling file in ${DL_ABS}: ${f}" >&2
    exit 1
  fi
done

echo "[2/5] Installing GitHub Actions workflow (.github/workflows/covenant-100-verify.yml)..."
mkdir -p "${REPO_ABS}/.github/workflows"
cp -p "${DL_ABS}/covenant-100-verify.yml" "${REPO_ABS}/.github/workflows/covenant-100-verify.yml"
chmod 0644 "${REPO_ABS}/.github/workflows/covenant-100-verify.yml"

echo "[3/5] Installing Git pre-commit guard (.git/hooks/pre-commit)..."
mkdir -p "${REPO_ABS}/.git/hooks"
cp -p "${DL_ABS}/pre-commit" "${REPO_ABS}/.git/hooks/pre-commit"
chmod 0755 "${REPO_ABS}/.git/hooks/pre-commit"

echo "[4/5] Installing RELEASE_NOTES_COVENANT_100.md and helper scripts..."
cp -p "${DL_ABS}/RELEASE_NOTES_COVENANT_100.md" "${REPO_ABS}/RELEASE_NOTES_COVENANT_100.md"
chmod 0644 "${REPO_ABS}/RELEASE_NOTES_COVENANT_100.md"

for script in "sign_covenant_100_receipt.sh" "assemble_release.sh"; do
  if [[ -f "${DL_ABS}/${script}" ]]; then
    cp -p "${DL_ABS}/${script}" "${REPO_ABS}/${script}"
    chmod 0755 "${REPO_ABS}/${script}"
    echo "  -> Installed executable helper: ${script}"
  fi
done

if [[ -f "${DL_ABS}/SHA256SUMS_TOOLING.txt" ]]; then
  cp -p "${DL_ABS}/SHA256SUMS_TOOLING.txt" "${REPO_ABS}/SHA256SUMS_TOOLING.txt"
  chmod 0644 "${REPO_ABS}/SHA256SUMS_TOOLING.txt"
fi

echo "[5/5] Provisioning allowed_signers trust anchor..."
if [[ -f "${PUBKEY_PATH}" ]]; then
  PUB_KEY_LINE="$(tr -d '\r\n' < "${PUBKEY_PATH}")"
  printf '%s namespaces="%s" %s\n' "${PRINCIPAL}" "${NAMESPACE}" "${PUB_KEY_LINE}" > "${REPO_ABS}/allowed_signers"
  chmod 0644 "${REPO_ABS}/allowed_signers"
  echo "  -> Wrote ${REPO_ABS}/allowed_signers from ${PUBKEY_PATH}"
elif [[ -f "${DL_ABS}/allowed_signers" ]]; then
  cp -p "${DL_ABS}/allowed_signers" "${REPO_ABS}/allowed_signers"
  chmod 0644 "${REPO_ABS}/allowed_signers"
  echo "  -> Copied pre-existing allowed_signers from ${DL_ABS}"
else
  printf '# Replace <SSH_ED25519_PUBLIC_KEY> with public key for did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU\n%s namespaces="%s" ssh-ed25519 <SSH_ED25519_PUBLIC_KEY>\n' "${PRINCIPAL}" "${NAMESPACE}" > "${REPO_ABS}/allowed_signers"
  chmod 0644 "${REPO_ABS}/allowed_signers"
  echo "  -> Created template ${REPO_ABS}/allowed_signers (populate public key before committing)."
fi

echo "[DONE] Covenant-100 repository scaffolding installed in: ${REPO_ABS}"
