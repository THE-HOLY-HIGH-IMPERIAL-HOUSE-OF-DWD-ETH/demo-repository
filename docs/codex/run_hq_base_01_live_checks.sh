#!/usr/bin/env bash
set -euo pipefail

: "${XP_AUDIT_PG_DSN:?Set XP_AUDIT_PG_DSN before running step 2 (e.g. export XP_AUDIT_PG_DSN='postgresql://...')}"

echo "[1/4] Signing Gold_Silver_Covenant and running CI checks..."
python3 sign_gold_silver_covenant.py && ./run_ci_checks.sh

echo "[2/4] Running make stack-check with WORM immutability probe..."
XP_AUDIT_PG_DSN="${XP_AUDIT_PG_DSN}" make stack-check

echo "[3/4] Validating screen-render manifest and image metadata..."
python3 check_screen_render_metadata.py hq-base-01-screen-renders-manifest.json

echo "[4/4] Building deployment bundle and SHA-256 checksums..."
./build_deployment_bundle.sh

echo "[DONE] All 4 verification and bundle staging steps completed."
