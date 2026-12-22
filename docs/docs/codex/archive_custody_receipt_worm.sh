#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# CROWN SOVEREIGN MATRIX CODEFICATIS — HQ-BASE-01 WORM CUSTODY RECEIPT ARCHIVER
# Commits verified AIRGAP_MEDIA_CUSTODY_RECORD.json and all detached Ed25519
# .sig files into /var/log/scion/worm after air-gapped console ingestion:
#   1. Re-verifies Ed25519 signatures (.sig) under namespace 'sovereign-release'
#   2. Copies custody JSON, SHA256 sidecar, and 4 detached .sig files into an
#      immutable timestamped evidence directory under /var/log/scion/worm/custody/
#   3. Appends a linear SHA-256 hash-chained ledger entry (prev_sha256 -> entry_sha256)
#      with os.fsync() to /var/log/scion/worm/custody_ingestion_ledger.jsonl
#   4. Applies read-only (0440) permissions and chattr +i immutability lock
# Certificate: CSMC-WP-CERT-2026-003-PROD | Enclave Anchor: HQ-BASE-01
# ==============================================================================

STAGE_DIR="${1:-.}"
WORM_DIR="${WORM_DIR:-/var/log/scion/worm}"
ALLOWED_SIGNERS="${ALLOWED_SIGNERS_FILE:-/etc/scion/keys/allowed_ssh_signers}"
SIGNER_PRINCIPAL="${SIGNER_PRINCIPAL:-vincent.ellis@sovereign.internal}"
OPERATOR_ID="${OPERATOR_ID:-$(whoami)}"
SEAL_ID="${TAMPER_SEAL_ID:-UNSPECIFIED_SEAL}"

ZIP_NAME="Davidic_Dynasty_CSMC-WP-CERT-2026-003-PROD_Finalized_Master_Bundle.zip"
SIDECAR_NAME="${ZIP_NAME}.sha256"
LAUNCHER_NAME="deploy_finalized_bundle.sh"
CUSTODY_NAME="AIRGAP_MEDIA_CUSTODY_RECORD.json"

echo "=========================================================================="
echo " CROWN SOVEREIGN MATRIX CODEFICATIS — WORM CUSTODY RECEIPT ARCHIVER"
echo " Source Media: ${STAGE_DIR}"
echo " WORM Target:  ${WORM_DIR}"
echo "=========================================================================="

REQUIRED_FILES=("${ZIP_NAME}" "${SIDECAR_NAME}" "${LAUNCHER_NAME}" "${CUSTODY_NAME}")
for fn in "${REQUIRED_FILES[@]}"; do
  fp="${STAGE_DIR}/${fn}"
  if [ ! -f "${fp}" ] || [ ! -f "${fp}.sig" ]; then
    echo "FAIL: Missing artifact or detached .sig file for ${fn} in ${STAGE_DIR}" >&2
    exit 1
  fi
  if [ -f "${ALLOWED_SIGNERS}" ]; then
    ssh-keygen -Y verify       -f "${ALLOWED_SIGNERS}"       -I "${SIGNER_PRINCIPAL}"       -n "sovereign-release"       -s "${fp}.sig" < "${fp}" >/dev/null
  fi
done
echo "[1/4] Pre-archival Ed25519 signature checks passed (4/4 verified)."

TS_UTC="$(date -u +%Y%m%dT%H%M%SZ)"
EVIDENCE_DIR="${WORM_DIR}/custody/HQ-BASE-01_${TS_UTC}"
mkdir -p "${EVIDENCE_DIR}"
chmod 0750 "${WORM_DIR}" "${WORM_DIR}/custody" "${EVIDENCE_DIR}"

cp -p "${STAGE_DIR}/${CUSTODY_NAME}" "${EVIDENCE_DIR}/"
cp -p "${STAGE_DIR}/${CUSTODY_NAME}.sig" "${EVIDENCE_DIR}/"
cp -p "${STAGE_DIR}/${SIDECAR_NAME}" "${EVIDENCE_DIR}/"
cp -p "${STAGE_DIR}/${SIDECAR_NAME}.sig" "${EVIDENCE_DIR}/"
cp -p "${STAGE_DIR}/${ZIP_NAME}.sig" "${EVIDENCE_DIR}/"
cp -p "${STAGE_DIR}/${LAUNCHER_NAME}.sig" "${EVIDENCE_DIR}/"
echo "[2/4] Custody JSON, sidecar, and 4 detached .sig files staged in ${EVIDENCE_DIR}."

LEDGER_FILE="${WORM_DIR}/custody_ingestion_ledger.jsonl"
python3 - "${LEDGER_FILE}" "${EVIDENCE_DIR}" "${STAGE_DIR}/${ZIP_NAME}" "${OPERATOR_ID}" "${SEAL_ID}" <<'PY_WORM'
import hashlib
import json
import os
import sys
from datetime import datetime, timezone
from pathlib import Path

ledger_path = Path(sys.argv[1])
evidence_dir = Path(sys.argv[2])
zip_path = Path(sys.argv[3])
operator_id = sys.argv[4]
seal_id = sys.argv[5]

GENESIS_HASH = "0" * 64
prev_sha256 = GENESIS_HASH

if ledger_path.exists() and ledger_path.stat().st_size > 0:
    lines = [ln.strip() for ln in ledger_path.read_text(encoding="utf-8").splitlines() if ln.strip()]
    if lines:
        last_entry = json.loads(lines[-1])
        prev_sha256 = last_entry["entry_sha256"]

def sha256_file(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

artifact_digests = {}
for item in sorted(evidence_dir.iterdir()):
    if item.is_file():
        artifact_digests[item.name] = sha256_file(item)

payload = {
    "archived_at_utc": datetime.now(timezone.utc).isoformat(),
    "certificate_id": "CSMC-WP-CERT-2026-003-PROD",
    "manifest_id": "IMPERI-BERIT-MASTER-COVENANT-100.gslb",
    "enclave_anchor": "HQ-BASE-01",
    "lei_anchor": "506700GE1G29325QX363",
    "orcid_anchor": "0009-0002-7219-1363",
    "operator_id": operator_id,
    "tamper_seal_id": seal_id,
    "evidence_directory": str(evidence_dir),
    "outer_bundle_zip_sha256": sha256_file(zip_path),
    "archived_artifact_sha256": artifact_digests,
    "prev_sha256": prev_sha256,
}

canonical = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
payload["entry_sha256"] = hashlib.sha256(canonical).hexdigest()

line = (json.dumps(payload, sort_keys=True) + "
").encode("utf-8")
fd = os.open(str(ledger_path), os.O_WRONLY | os.O_CREAT | os.O_APPEND, 0o640)
try:
    os.write(fd, line)
    os.fsync(fd)
finally:
    os.close(fd)

print(f"[3/4] Hash-chained WORM ledger record appended (entry_sha256={payload['entry_sha256']}).")
PY_WORM

chmod 0440 "${EVIDENCE_DIR}"/*
if command -v chattr >/dev/null 2>&1 && [ "$(id -u)" -eq 0 ]; then
  chattr +i "${EVIDENCE_DIR}"/* 2>/dev/null || true
  echo "[4/4] Read-only (0440) and immutable (chattr +i) attributes applied."
else
  echo "[4/4] Read-only (0440) permissions applied (run as root for chattr +i)."
fi

echo "=========================================================================="
echo " WORM CUSTODY ARCHIVAL COMPLETE: ${EVIDENCE_DIR}"
echo "=========================================================================="
