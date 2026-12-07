#!/usr/bin/env bash
set -euo pipefail

BUNDLE_VERSION="${BUNDLE_VERSION:-v2026.003-PROD}"
ENCLAVE="${ENCLAVE:-HQ-BASE-01}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
STAGE_DIR="/tmp/xp-bundle-${ENCLAVE}-${BUNDLE_VERSION}-${STAMP}"
ARCHIVE_PATH="/tmp/xp-reserve-oid4vci-gateway-${BUNDLE_VERSION}-${STAMP}.tar.gz"

FILES=(
  "Makefile"
  "run_ci_checks.sh"
  "xp_oid4vci_gateway.py"
  "verify_xp_credentials.py"
  "sign_gold_silver_covenant.py"
  "gold-silver-covenant-jwt-vc.json"
  "xp-gold-silver-covenant-signed.jwt"
  "xp-issuer-ed25519-public.pem"
  "test_worm_immutability.py"
  "scion-xp-policy.yaml"
  "scion_xp_infiltration_guard.py"
  "xp-oid4vci-stack-check.service"
  "xp-oid4vci-stack-check.timer"
  "xp-oid4vci-stack-check-notify@.service"
  "xp-stack-check-textfile.sh"
  "stack-check.env"
  "prometheus.yml"
  "xp-oid4vci-gateway-alerts.yml"
  "xp-oid4vci-dashboard-provider.yml"
  "xp-oid4vci-gateway-dashboard.json"
  "hq-base-01-screen-renders-manifest.json"
  "check_screen_render_metadata.py"
  "30b1e6ce-54db-4466-a224-637f0cf6c8bd.jpeg"
  "41ddf2da-f969-4c48-b0d2-93d0cca54304.jpeg"
  "6d321712-7005-422b-9cf6-2dd8dbb393f9.jpeg"
  "4201fbc6-71a5-42df-b8b1-e409721896ff.jpeg"
)

mkdir -p "${STAGE_DIR}/artifacts"

copied=0
for rel in "${FILES[@]}"; do
  if [ -f "${rel}" ]; then
    mkdir -p "$(dirname "${STAGE_DIR}/artifacts/${rel}")"
    cp -p "${rel}" "${STAGE_DIR}/artifacts/${rel}"
    copied=$((copied + 1))
  else
    echo "[SKIP] Missing optional/local file: ${rel}"
  fi
done

(
  cd "${STAGE_DIR}/artifacts"
  find . -type f | sort | xargs sha256sum > "${STAGE_DIR}/SHA256SUMS"
)

tar -czf "${ARCHIVE_PATH}" -C "${STAGE_DIR}" artifacts SHA256SUMS
sha256sum "${ARCHIVE_PATH}" > "${ARCHIVE_PATH}.sha256"

echo "[OK] Staged ${copied} files -> ${ARCHIVE_PATH}"
cat "${ARCHIVE_PATH}.sha256"
