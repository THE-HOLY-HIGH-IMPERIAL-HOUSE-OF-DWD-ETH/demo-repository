#!/usr/bin/env bash
# ==============================================================================
# HQ-BASE-01 Sovereign Matrix v5 — One-Command POSIX Git Hook Installer
# ==============================================================================
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
HOOK_PATH="${REPO_ROOT}/.git/hooks/pre-commit"

git -C "${REPO_ROOT}" config core.autocrlf false
git -C "${REPO_ROOT}" config core.eol lf

cat << 'EOF' > "${HOOK_PATH}"
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "${REPO_ROOT}"

MASTER_ZIP="HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip"
TRUST_PRINCIPAL="crown.sovereign.matrix.pos.2026"

echo "=== [PRE-COMMIT 1/3] Checking Line-Ending Discipline ==="
for f in *.sh *.ps1 *.yml *.md *.txt allowed_signers .gitattributes; do
  if [[ -f "$f" ]] && grep -q $'\r' "$f"; then
    echo "[BLOCKED] CRLF line ending detected in LF-enforced file: $f" >&2
    exit 1
  fi
done
echo "[PASS] Strict LF verified."

echo "=== [PRE-COMMIT 2/3] Verifying Ed25519 Trust Anchor ==="
if [[ -f "allowed_signers" ]]; then
  if ! grep -q "${TRUST_PRINCIPAL}" allowed_signers || ! grep -q "ssh-ed25519" allowed_signers; then
    echo "[BLOCKED] allowed_signers missing valid ${TRUST_PRINCIPAL} Ed25519 entry." >&2
    exit 1
  fi
  echo "[PASS] Trust anchor verified."
fi

echo "=== [PRE-COMMIT 3/3] Auditing Master ZIP Container ==="
if [[ -f "${MASTER_ZIP}" ]]; then
  bash ./verify_v5_master.sh .
else
  echo "[SKIP] ${MASTER_ZIP} not present in working tree."
fi

echo "[PRE-COMMIT PASS] Ready to commit."
EOF

chmod +x "${HOOK_PATH}"
echo "[PASS] Installed ${HOOK_PATH} and locked core.autocrlf=false."
