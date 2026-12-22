#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# CROWN SOVEREIGN MATRIX CODEFICATIS — HQ-BASE-01 OFFLINE CUSTODY VERIFIER
# Validates on the air-gapped HQ-BASE-01 enclave console prior to deployment:
#   1. Detached Ed25519 signatures (.sig) under namespace 'sovereign-release' for:
#      - Davidic_Dynasty_CSMC-WP-CERT-2026-003-PROD_Finalized_Master_Bundle.zip
#      - Davidic_Dynasty_CSMC-WP-CERT-2026-003-PROD_Finalized_Master_Bundle.zip.sha256
#      - deploy_finalized_bundle.sh
#      - AIRGAP_MEDIA_CUSTODY_RECORD.json
#   2. Outer ZIP SHA-256 digest against .sha256 sidecar & AIRGAP_MEDIA_CUSTODY_RECORD.json
#   3. Sovereign root anchors (Certificate, Enclave, LEI, ORCID, $DVDC Contract)
#   4. Optional automatic handoff to ./deploy_finalized_bundle.sh (--auto-deploy)
# Certificate: CSMC-WP-CERT-2026-003-PROD | Enclave Anchor: HQ-BASE-01
# ==============================================================================

STAGE_DIR="${1:-.}"
ALLOWED_SIGNERS="${ALLOWED_SIGNERS_FILE:-/etc/scion/keys/allowed_ssh_signers}"
SIGNER_PRINCIPAL="${SIGNER_PRINCIPAL:-vincent.ellis@sovereign.internal}"
AUTO_DEPLOY="${2:-}"

ZIP_NAME="Davidic_Dynasty_CSMC-WP-CERT-2026-003-PROD_Finalized_Master_Bundle.zip"
SIDECAR_NAME="${ZIP_NAME}.sha256"
LAUNCHER_NAME="deploy_finalized_bundle.sh"
CUSTODY_NAME="AIRGAP_MEDIA_CUSTODY_RECORD.json"

ZIP_PATH="${STAGE_DIR}/${ZIP_NAME}"
SIDECAR_PATH="${STAGE_DIR}/${SIDECAR_NAME}"
LAUNCHER_PATH="${STAGE_DIR}/${LAUNCHER_NAME}"
CUSTODY_PATH="${STAGE_DIR}/${CUSTODY_NAME}"

echo "=========================================================================="
echo " CROWN SOVEREIGN MATRIX CODEFICATIS — HQ-BASE-01 OFFLINE CUSTODY VERIFIER"
echo " Staging Media Path: ${STAGE_DIR}"
echo " Allowed Signers:    ${ALLOWED_SIGNERS}"
echo "=========================================================================="

# 1. Verify presence of all four release artifacts and their detached .sig files
echo "[1/4] Checking presence of release artifacts and detached Ed25519 .sig files..."
REQUIRED_ARTIFACTS=("${ZIP_PATH}" "${SIDECAR_PATH}" "${LAUNCHER_PATH}" "${CUSTODY_PATH}")
for artifact in "${REQUIRED_ARTIFACTS[@]}"; do
  if [ ! -f "${artifact}" ]; then
    echo "FAIL: Missing required custody artifact: ${artifact}" >&2
    exit 1
  fi
  if [ ! -f "${artifact}.sig" ]; then
    echo "FAIL: Missing detached Ed25519 signature file: ${artifact}.sig" >&2
    exit 1
  fi
done

if [ ! -f "${ALLOWED_SIGNERS}" ]; then
  echo "FAIL: Offline allowed_ssh_signers keyring not found at ${ALLOWED_SIGNERS}" >&2
  exit 1
fi
echo "    -> PASS: All 4 custody artifacts and 4 detached .sig files present."

# 2. Verify every detached Ed25519 signature offline using ssh-keygen -Y verify
echo "[2/4] Verifying detached Ed25519 signatures (namespace: sovereign-release)..."
for artifact in "${REQUIRED_ARTIFACTS[@]}"; do
  if ! ssh-keygen -Y verify         -f "${ALLOWED_SIGNERS}"         -I "${SIGNER_PRINCIPAL}"         -n "sovereign-release"         -s "${artifact}.sig" < "${artifact}" >/dev/null 2>&1; then
    echo "FAIL: Ed25519 signature verification FAILED for $(basename "${artifact}")!" >&2
    exit 2
  fi
  echo "    -> VERIFIED SIG: $(basename "${artifact}").sig"
done

# 3. Cross-check outer ZIP SHA-256 against sidecar and AIRGAP_MEDIA_CUSTODY_RECORD.json
echo "[3/4] Cross-checking SHA-256 digests across ZIP, sidecar, and custody manifest..."
ACTUAL_ZIP_SHA="$(sha256sum "${ZIP_PATH}" | awk '{print $1}')"
SIDECAR_ZIP_SHA="$(awk '{print $1}' "${SIDECAR_PATH}" | tr -d '[:space:]')"

if [ "${ACTUAL_ZIP_SHA}" != "${SIDECAR_ZIP_SHA}" ]; then
  echo "FAIL: Outer ZIP SHA-256 (${ACTUAL_ZIP_SHA}) != Sidecar SHA-256 (${SIDECAR_ZIP_SHA})" >&2
  exit 2
fi

python3 - "${CUSTODY_PATH}" "${ACTUAL_ZIP_SHA}" <<'PY_CUSTODY'
import json, sys

custody_file, actual_zip_sha = sys.argv[1], sys.argv[2]
with open(custody_file, "r", encoding="utf-8") as fh:
    doc = json.load(fh)

assert doc.get("certificate_id") == "CSMC-WP-CERT-2026-003-PROD", "Invalid certificate_id"
assert doc.get("manifest_id") == "IMPERI-BERIT-MASTER-COVENANT-100.gslb", "Invalid manifest_id"

anchors = doc.get("sovereign_anchors", doc.get("root_anchors", {}))
assert anchors.get("enclave_anchor") == "HQ-BASE-01", "Invalid enclave_anchor"
assert anchors.get("lei") == "506700GE1G29325QX363", "Invalid LEI anchor"
assert anchors.get("orcid") == "0009-0002-7219-1363", "Invalid ORCID anchor"

asset = doc.get("settlement_asset", {})
if asset:
    assert asset.get("contract") == "0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48", "Invalid $DVDC contract"

artifacts = doc.get("custody_artifacts", doc.get("release_artifacts", {}))
recorded_zip_sha = (
    artifacts.get("master_bundle_zip_sha256")
    or artifacts.get("outer_archive_sha256")
    or doc.get("master_bundle_zip_sha256")
)
if recorded_zip_sha:
    assert recorded_zip_sha == actual_zip_sha, f"Custody JSON ZIP SHA mismatch: {recorded_zip_sha} != {actual_zip_sha}"

print("    -> PASS: AIRGAP_MEDIA_CUSTODY_RECORD.json anchors & SHA-256 cross-check verified.")
PY_CUSTODY

# 4. Optional handoff to deploy_finalized_bundle.sh
echo "[4/4] All offline Ed25519 signatures and SHA-256 digests verified with zero drift."
if [ "${AUTO_DEPLOY}" = "--auto-deploy" ]; then
  echo "Launching verified air-gapped deployment: ${LAUNCHER_PATH}..."
  chmod 0750 "${LAUNCHER_PATH}"
  exec "${LAUNCHER_PATH}" "${ZIP_PATH}" "${SIDECAR_PATH}"
else
  echo "Ready for air-gapped execution:"
  echo "  chmod 0750 ${LAUNCHER_PATH}"
  echo "  ${LAUNCHER_PATH} ${ZIP_PATH} ${SIDECAR_PATH}"
fi
