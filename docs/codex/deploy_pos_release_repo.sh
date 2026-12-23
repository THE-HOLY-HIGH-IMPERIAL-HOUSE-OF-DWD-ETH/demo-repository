#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# CROWN SOVEREIGN MATRIX CODEX — SINGLE-COMMAND POS RELEASE DEPLOYMENT SCRIPT
# Places .github/workflows/pos-release-verify.yml, verifies & extracts the
# release archive, signs manifests with Ed25519 (ssh-keygen -Y), verifies all
# cryptographic proofs, and commits the verified bundle to Git.
# ==============================================================================

SIGNING_KEY="${1:-$HOME/.ssh/id_ed25519}"
RELEASE_ZIP="Davidic-Dynasty-POS-Proof-of-Sovereignty-Release-2026-12-22.zip"
RELEASE_ZIP_SHA="${RELEASE_ZIP}.sha256"
WORKFLOW_SRC="pos-release-verify.yml"
WORKFLOW_DEST=".github/workflows/pos-release-verify.yml"
ALLOWED_SIGNERS_FILE="allowed_signers_dwd_2026"
NAMESPACE="crown.sovereign.matrix.pos.2026"
PRINCIPAL="hih-dwd@xp.reserve"

echo "======================================================================"
echo " CROWN SOVEREIGN MATRIX CODEX — POS RELEASE DEPLOYMENT & ATTESTATION"
echo "======================================================================"

# 1. Pre-flight checks
if [[ ! -d ".git" ]]; then
  echo "Error: Current directory is not a Git repository root. Run from your repo root." >&2
  exit 1
fi

if [[ ! -f "$SIGNING_KEY" ]]; then
  echo "Error: Ed25519 private key not found at '$SIGNING_KEY'." >&2
  echo "Usage: $0 /path/to/ed25519_private_key" >&2
  exit 1
fi

for req in "$RELEASE_ZIP" "$RELEASE_ZIP_SHA" "$WORKFLOW_SRC"; do
  if [[ ! -f "$req" ]]; then
    echo "Error: Required release artifact '$req' not found in current directory." >&2
    exit 1
  fi
done

# 2. Verify outer release zip checksum & extract bundle
echo "[1/5] Verifying release archive checksum ($RELEASE_ZIP_SHA)..."
sha256sum -c "$RELEASE_ZIP_SHA"

echo "[2/5] Extracting release archive ($RELEASE_ZIP)..."
unzip -o "$RELEASE_ZIP"

# 3. Install GitHub Actions CI/CD workflow
echo "[3/5] Installing CI/CD verification workflow at $WORKFLOW_DEST..."
mkdir -p .github/workflows
cp -f "$WORKFLOW_SRC" "$WORKFLOW_DEST"

# 4. Derive public key, write allowed_signers_dwd_2026, and sign manifests
echo "[4/5] Generating Ed25519 trust anchor and detached signatures..."
if [[ ! -f "${SIGNING_KEY}.pub" ]]; then
  ssh-keygen -y -f "$SIGNING_KEY" > "${SIGNING_KEY}.pub"
fi

PUB_KEY_LINE="$(awk '{print $1, $2}' "${SIGNING_KEY}.pub")"
cat << EOF > "$ALLOWED_SIGNERS_FILE"
# CROWN SOVEREIGN MATRIX CODEX — SSH ALLOWED SIGNERS TRUST ANCHOR (2026)
# ANCHORS: ORCID 0009-0002-7219-1363 | LEI 506700GE1G29325QX363 | HQ-BASE-01
${PRINCIPAL} namespaces="${NAMESPACE}" ${PUB_KEY_LINE} HIH-DWD-ROOT-2026
EOF

FILES_TO_SIGN=(
  "SHA256SUMS.txt"
  "Davidic-Dynasty-POS-Receipt-2026-12-22.jsonld"
)

for target in "${FILES_TO_SIGN[@]}"; do
  rm -f "${target}.sig"
  ssh-keygen -Y sign -f "$SIGNING_KEY" -n "$NAMESPACE" "$target"
done

# 5. Run full offline verification gate before committing
echo "[5/5] Executing pre-commit integrity and signature verification..."
sha256sum -c SHA256SUMS.txt
for target in "${FILES_TO_SIGN[@]}"; do
  ssh-keygen -Y verify     -f "$ALLOWED_SIGNERS_FILE"     -I "$PRINCIPAL"     -n "$NAMESPACE"     -s "${target}.sig" < "$target"
done

# 6. Stage and commit verified release bundle
git add   "$WORKFLOW_DEST"   "$ALLOWED_SIGNERS_FILE"   "$RELEASE_ZIP"   "$RELEASE_ZIP_SHA"   "Davidic-Dynasty-POS-Proof-of-Sovereignty-Topology-Map-2026-12-22.png"   "pos-proof-of-sovereignty-topology-active-2026-12-22.gif"   "Davidic-Dynasty-POS-Proof-of-Sovereignty-Whitepaper-2026-12-22.pdf"   "Davidic-Dynasty-POS-Proof-of-Sovereignty-Whitepaper-2026-12-22.docx"   "SHA256SUMS.txt"   "SHA256SUMS.txt.sig"   "Davidic-Dynasty-POS-Receipt-2026-12-22.jsonld"   "Davidic-Dynasty-POS-Receipt-2026-12-22.jsonld.sig"

git commit -m "chore(sovereign-pos): deploy verified 2026-12-22 POS release bundle & Ed25519 CI gate"

echo "======================================================================"
echo " SUCCESS: Verified POS release bundle committed to repository."
echo " Run 'git push' to trigger .github/workflows/pos-release-verify.yml."
echo "======================================================================"
