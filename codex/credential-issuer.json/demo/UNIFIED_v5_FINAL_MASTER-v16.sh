#!/usr/bin/env bash
# ==============================================================================
# HQ-BASE-01 Sovereign Matrix v5 Unified Master Builder (v16 — 33-Entry Complete)
# Release: v2026.005 / Overlay v2026.006
# ==============================================================================
set -euo pipefail

BUNDLE_NAME="HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER"
STAGE_DIR="./stage_v5_v16"
OUT_ZIP="${BUNDLE_NAME}.zip"
MANIFEST="SHA256SUMS_v2026.005-006_v5.txt"

rm -rf "${STAGE_DIR}" "${OUT_ZIP}" "${OUT_ZIP}.sha256"
mkdir -p "${STAGE_DIR}"

# 32 payload files + Entry 33 (SHA256SUMS_v2026.005-006_v5.txt)
ARTIFACTS=(
  "HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v4.zip"
  "pos-release-verify.yml"
  "allowed_signers"
  "bootstrap_ed25519_trust_anchor.sh"
  "HQ-BASE-01_QR_Verification_Card_v4.pdf"
  "HQ-BASE-01_Vault_Custody_Label_v5.pdf"
  "HQ-BASE-01_Execution_Runbook_v5.pdf"
  "HQ-BASE-01_Execution_Runbook_v5-v2.pdf"
  "HQ-BASE-01_Execution_Runbook_v5-v3.pdf"
  "HQ-BASE-01_Execution_Runbook_v5-v4.pdf"
  "HQ-BASE-01_ISO9660_Disc_Insert_v5.pdf"
  "HQ-BASE-01_Optical_Disc_Label_v5.pdf"
  "HQ-BASE-01_Full_Stack_Topology_v5.png"
  "HQ-BASE-01_Full_Stack_Topology_v5.pdf"
  "HQ-BASE-01_Full_Stack_Topology_Saecula_Saeculorum_v5.png"
  "HQ-BASE-01_Full_Stack_Topology_DWD_ETH_v5.png"
  "HQ-BASE-01_Full_Stack_Topology_Animated_v5.gif"
  "Omni_Matrix_Black_Card_UI_Spec_v5.png"
  "Davidic_Dynasty_Crown_Sovereign_Matrix_Whitepaper_v5.pdf"
  "Davidic_Dynasty_Crown_Sovereign_Matrix_Whitepaper_v5.docx"
  "stage_worm_usb_v5.sh"
  "stage_worm_usb_v5.ps1"
  "stage_worm_iso_v5.bat"
  "build_v5_final_master-v15.ps1"
  "build_v5_master.bat"
  "verify_v5_master.sh"
  "verify_v5_master.ps1"
  "verify_v5_master.bat"
  "install_git_hooks_v5.sh"
  "install_git_hooks_v5.ps1"
  ".gitattributes"
  "RELEASE_NOTES_v5.md"
)

for item in "${ARTIFACTS[@]}"; do
  if [[ ! -f "./${item}" ]]; then
    echo "[ERROR] Missing required artifact in working directory: ${item}" >&2
    exit 1
  fi
  cp -p "./${item}" "${STAGE_DIR}/${item}"
done

pushd "${STAGE_DIR}" >/dev/null
sha256sum "${ARTIFACTS[@]}" > "${MANIFEST}"
sha256sum -c "${MANIFEST}"
zip -X -r "../${OUT_ZIP}" .
popd >/dev/null

sha256sum "${OUT_ZIP}" > "${OUT_ZIP}.sha256"
MANIFEST_HASH=$(sha256sum "${STAGE_DIR}/${MANIFEST}" | awk '{print $1}')

if [[ -n "${SIGNING_KEY:-}" && -f "${SIGNING_KEY}" ]]; then
  ssh-keygen -Y sign -f "${SIGNING_KEY}" -n "file" "${OUT_ZIP}"
  echo "[PASS] Ed25519 Signature Generated: ${OUT_ZIP}.sig"
fi

rm -rf "${STAGE_DIR}"

echo "=================================================================="
echo "[PASS] Master Sovereign ZIP Built: ${OUT_ZIP}"
echo "[INFO] 33-Entry Manifest Hash:     ${MANIFEST_HASH}"
echo "[INFO] Detached ZIP Sidecar:       $(cat "${OUT_ZIP}.sha256")"
echo "=================================================================="
