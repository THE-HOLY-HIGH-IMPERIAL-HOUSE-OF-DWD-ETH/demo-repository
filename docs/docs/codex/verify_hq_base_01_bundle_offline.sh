#!/usr/bin/env bash
# ==============================================================================
# SCRIPT:      verify_hq_base_01_bundle_offline.sh
# PURPOSE:     Offline cryptographic & structural verification of extracted
#              HQ-BASE-01 Sovereign Matrix Bundle v2026.005 + Overlay v2026.006
# AUTHORITY:   The Holy High Imperial House of DWD (LEI: 506700GE1G29325QX363)
# ==============================================================================

set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

PASS_COUNT=0
FAIL_COUNT=0

pass() { printf '[PASS] %s\n' "$1"; PASS_COUNT=$((PASS_COUNT + 1)); }
fail() { printf '[FAIL] %s\n' "$1"; FAIL_COUNT=$((FAIL_COUNT + 1)); }

echo "=============================================================================="
echo " OFFLINE AUDITOR VERIFICATION: HQ-BASE-01 SOVEREIGN MATRIX BUNDLE (v2026.005)"
echo "=============================================================================="

# Step 1: Verify SHA256SUMS_v2026.005.txt presence and digests
if [[ -f "SHA256SUMS_v2026.005.txt" ]]; then
    if sha256sum -c "SHA256SUMS_v2026.005.txt"; then
        pass "All bundle artifacts match SHA256SUMS_v2026.005.txt digests."
    else
        fail "One or more files failed SHA-256 verification."
    fi
else
    fail "Missing SHA256SUMS_v2026.005.txt manifest."
fi

# Step 2: Verify executable bit on overlay script
if [[ -x "Deploy_hq_base_01_overlay_patch_v2026.006.sh" ]]; then
    pass "Deploy_hq_base_01_overlay_patch_v2026.006.sh has executable permissions."
else
    fail "Deploy_hq_base_01_overlay_patch_v2026.006.sh is missing executable permissions (run chmod 0750)."
fi

# Step 3: Verify inner tar.gz integrity and contents
if tar -tzf "HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005.tar.gz" >/dev/null 2>&1; then
    pass "Inner archive HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005.tar.gz passed gzip/tar integrity check."
else
    fail "Inner archive HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005.tar.gz is corrupted."
fi

# Step 4: Validate JSON-LD manifest syntax and canonical identifiers
if command -v python3 >/dev/null 2>&1; then
    if python3 -c '
import json
d = json.load(open("Davidic_Dynasty_Normalized_Manifest_2026-12-26.json", encoding="utf-8"))
assert d["authority"]["lei"] == "506700GE1G29325QX363"
assert d["authority"]["orcid"] == "0009-0002-7219-1363"
assert d["reservesAndSettlement"]["suite002EdgeCorridorPoolUSD"] == "4.32e30"
assert d["reservesAndSettlement"]["oid4vciIssuer"] == "https://xp.reserve"
' 2>/dev/null; then
        pass "Normalized JSON-LD manifest schema & canonical anchors validated (LEI, ORCID, 4.32e30, https://xp.reserve)."
    else
        fail "Normalized JSON-LD manifest failed structural assertion."
    fi
else
    echo "[SKIP] python3 not installed; skipped JSON structural assertion."
fi

echo "------------------------------------------------------------------------------"
echo " SUMMARY: ${PASS_COUNT} PASSED | ${FAIL_COUNT} FAILED"
echo "------------------------------------------------------------------------------"

if [[ "${FAIL_COUNT}" -ne 0 ]]; then
    exit 1
fi
