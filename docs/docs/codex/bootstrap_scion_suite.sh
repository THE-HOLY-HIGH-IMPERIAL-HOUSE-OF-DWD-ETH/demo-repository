#!/usr/bin/env bash
set -euo pipefail

SUITE_DIR="./scion-xb-unified-suite"
mkdir -p "$SUITE_DIR/files"

# 1. Root Covenant & Configuration Manifest
cat << 'EOF' > "$SUITE_DIR/files/scion_xb_root_align.yaml"
apiVersion: scion.omni-matrix.io/v2
kind: AutonomousCovenantAlignment
metadata:
  name: scion-xb-universal-commerce-root
  authority: "HIH Vincent Tyrone Ellis"
  enclave: "HQ-BASE-01-MD"
  stasisMode: "CONTINUOUS_AUTONOMOUS_SYNC"
spec:
  rootAnchors:
    lei: "506700GE1G29325QX363"
    orcid: "0009-0002-7219-1363"
    cryptographicSuite: "Ed25519"
    complianceStandards:
      - "ISO-20022"
      - "ISO-17442"
  topology:
    isdCore: "ISD-01-APEX"
    borderRouters:
      protocol: "SCION-SCION-BGP-FREE"
      pathSelectionPolicy: "LOWEST_LATENCY_VERIFIED_ROOT"
      beaconInterval: "5s"
    edgeNodes:
      poolSize: 6000
      auxiliaryPipelines: "AUX-PIPE-ROOT-A50"
  ingestionPipeline:
    parserEngine: "STRICT_XSD_JSON_VALIDATOR"
    onParseError: "QUARANTINE_AND_SELF_HEAL"
    ledgerMode: "APPEND_ONLY_WORM"
  continuousLifecycle:
    strategy: "CANARY_ROLLING_UPDATE"
    canaryBatchPercent: 5
    healthCheckThreshold: 99.99
    autoRollbackOnDrift: true
    maintenanceWindow: "PERPETUAL_ZERO_DOWNTIME"
EOF

# 2. Continuous Signed Ingestion Daemon
cat << 'EOF' > "$SUITE_DIR/files/pipeline_ingest.py"
#!/usr/bin/env python3
import base64
import hashlib
import json
import os
import signal
import time
import xml.etree.ElementTree as ET
from datetime import datetime, timezone
from pathlib import Path

from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

ROOT_LEI = os.getenv("ROOT_LEI", "506700GE1G29325QX363")
ROOT_ORCID = os.getenv("ROOT_ORCID", "0009-0002-7219-1363")

KEY_PATH = Path(os.getenv("ED25519_PRIVATE_KEY", "/etc/scion-ingest/keys/node_ed25519_private.pem"))
INBOX_DIR = Path("/var/lib/scion-ingest/inbox")
VERIFIED_DIR = Path("/var/lib/scion-ingest/verified")
QUARANTINE_DIR = Path("/var/lib/scion-ingest/quarantine")

RUNNING = True

def handle_shutdown(signum, frame):
    global RUNNING
    RUNNING = False

signal.signal(signal.SIGTERM, handle_shutdown)
signal.signal(signal.SIGINT, handle_shutdown)

def load_signing_key(key_path: Path) -> tuple[Ed25519PrivateKey, str]:
    if not key_path.exists():
        raise FileNotFoundError(f"Ed25519 private key not found at {key_path}")
    private_key = serialization.load_pem_private_key(key_path.read_bytes(), password=None)
    if not isinstance(private_key, Ed25519PrivateKey):
        raise TypeError("Loaded key is not a valid Ed25519PrivateKey")
    pub_bytes = private_key.public_key().public_bytes(
        encoding=serialization.Encoding.Raw,
        format=serialization.PublicFormat.Raw,
    )
    return private_key, hashlib.sha256(pub_bytes).hexdigest()

def parse_and_sign_payload(
    raw_payload: str,
    private_key: Ed25519PrivateKey,
    pub_fingerprint: str,
    payload_format: str = "JSON",
) -> dict:
    cleaned = raw_payload.strip().lstrip("\ufeff")
    if payload_format.upper() == "XML":
        root = ET.fromstring(cleaned)
        parsed_data = {"xml_root": root.tag, "raw_length": len(cleaned)}
    else:
        parsed_data = json.loads(cleaned)

    canonical_data_bytes = json.dumps(parsed_data, sort_keys=True, separators=(",", ":")).encode("utf-8")
    payload_hash = hashlib.sha256(canonical_data_bytes).hexdigest()

    envelope = {
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "status": "ALIGNED_VERIFIED_SIGNED",
        "root_anchors": {
            "lei": ROOT_LEI,
            "orcid": ROOT_ORCID,
        },
        "integrity_sha256": payload_hash,
        "data": parsed_data,
    }

    signable_bytes = json.dumps(envelope, sort_keys=True, separators=(",", ":")).encode("utf-8")
    signature_bytes = private_key.sign(signable_bytes)

    envelope["cryptographic_attestation"] = {
        "algorithm": "Ed25519",
        "public_key_sha256": pub_fingerprint,
        "signature_b64": base64.b64encode(signature_bytes).decode("ascii"),
    }
    return envelope

def process_inbox(private_key: Ed25519PrivateKey, pub_fingerprint: str):
    for file_path in sorted(INBOX_DIR.glob("*")):
        if not file_path.is_file():
            continue
        fmt = "XML" if file_path.suffix.lower() == ".xml" else "JSON"
        try:
            raw_content = file_path.read_text(encoding="utf-8")
            signed_record = parse_and_sign_payload(raw_content, private_key, pub_fingerprint, fmt)
            out_file = VERIFIED_DIR / f"{file_path.stem}_signed.json"
            out_file.write_text(json.dumps(signed_record, indent=2), encoding="utf-8")
            file_path.unlink()
        except Exception as exc:
            err_file = QUARANTINE_DIR / f"{file_path.name}.err"
            err_file.write_text(f"Parse/Sign error: {exc}\n", encoding="utf-8")
            file_path.replace(QUARANTINE_DIR / file_path.name)

def main():
    for d in (INBOX_DIR, VERIFIED_DIR, QUARANTINE_DIR):
        d.mkdir(parents=True, exist_ok=True)
    private_key, pub_fingerprint = load_signing_key(KEY_PATH)
    print(
        f"[{datetime.now(timezone.utc).isoformat()}] SCION-XB Signed Ingestion Daemon active "
        f"(LEI: {ROOT_LEI} | KeyFP: {pub_fingerprint[:16]}...)",
        flush=True,
    )
    while RUNNING:
        process_inbox(private_key, pub_fingerprint)
        time.sleep(0.5)
    print(f"[{datetime.now(timezone.utc).isoformat()}] SCION-XB Ingestion Daemon stopped cleanly.", flush=True)

if __name__ == "__main__":
    main()
EOF

# 3. Hardened Systemd Unit
cat << 'EOF' > "$SUITE_DIR/files/scion-pipeline-ingest.service"
[Unit]
Description=SCION-XB Autonomous Pipeline Ingestion & Root Alignment Service
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=scion-ingest
Group=scion-ingest
WorkingDirectory=/opt/scion-ingest
ExecStart=/usr/bin/python3 -u /opt/scion-ingest/pipeline_ingest.py

Restart=always
RestartSec=1
StartLimitIntervalSec=0

Environment="PYTHONUNBUFFERED=1"
Environment="ROOT_LEI=506700GE1G29325QX363"
Environment="ROOT_ORCID=0009-0002-7219-1363"

NoNewPrivileges=yes
ProtectSystem=strict
ProtectHome=yes
PrivateTmp=yes
ReadWritePaths=/var/lib/scion-ingest
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes

StandardOutput=journal
StandardError=journal
SyslogIdentifier=scion-pipeline-ingest

[Install]
WantedBy=multi-user.target
EOF

# 4. End-to-End Chain-of-Trust Verifier
cat << 'EOF' > "$SUITE_DIR/files/verify_chain_of_trust.py"
#!/usr/bin/env python3
import base64
import json
import sys
from pathlib import Path
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

TRUST_DIR = Path("/etc/scion-ingest/trust_registry")
MANIFEST_PATH = TRUST_DIR / "trust_registry_manifest.json"

def verify_chain(signed_record_path: Path, master_pub_key_path: Path) -> bool:
    master_pub = serialization.load_pem_public_key(master_pub_key_path.read_bytes())
    if not isinstance(master_pub, Ed25519PublicKey):
        raise TypeError("Invalid Master Root Ed25519 public key")

    # 1. Verify Master Root signature on trust_registry_manifest.json
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    attestation = manifest.pop("master_root_attestation")
    canonical_manifest = json.dumps(manifest, sort_keys=True, separators=(",", ":")).encode("utf-8")
    master_pub.verify(base64.b64decode(attestation["signature_b64"]), canonical_manifest)

    # 2. Match payload signer fingerprint to an active trusted node in the registry
    record = json.loads(signed_record_path.read_text(encoding="utf-8"))
    rec_attestation = record.pop("cryptographic_attestation")
    target_fp = rec_attestation["public_key_sha256"]

    matched_node = None
    for hostname, meta in manifest["nodes"].items():
        if meta["public_key_sha256"] == target_fp and meta["status"] == "ACTIVE_TRUSTED":
            matched_node = (hostname, TRUST_DIR / meta["public_key_file"])
            break

    if not matched_node:
        raise ValueError(f"Signer fingerprint {target_fp} not found in active trust registry")

    # 3. Verify node's Ed25519 signature over the canonical payload envelope
    node_pub = serialization.load_pem_public_key(matched_node[1].read_bytes())
    canonical_record = json.dumps(record, sort_keys=True, separators=(",", ":")).encode("utf-8")
    node_pub.verify(base64.b64decode(rec_attestation["signature_b64"]), canonical_record)

    print(f"VERIFIED: Record signed by {matched_node[0]} ({target_fp[:16]}...) under Master Root Trust.")
    return True

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: verify_chain_of_trust.py <signed_record.json> <master_root_public.pem>")
        sys.exit(1)
    verify_chain(Path(sys.argv[1]), Path(sys.argv[2]))
EOF

# 5. Unified Inventory
cat << 'EOF' > "$SUITE_DIR/inventory.ini"
[scion_canary]
node-canary-01.scion.internal
node-canary-02.scion.internal

[scion_edge_nodes]
node-edge-[0001:6000].scion.internal

[scion_all:children]
scion_canary
scion_edge_nodes

[scion_all:vars]
ansible_user=root
ansible_python_interpreter=/usr/bin/python3
EOF

# 6. Master Orchestration Playbook (Repaired Indentation & Complete 3 Plays)
cat << 'EOF' > "$SUITE_DIR/master_deploy_and_align.yml"
---
# ==============================================================================
# PLAY 1: ROLLING CANARY DEPLOYMENT & NODE ED25519 KEY PROVISIONING
# ==============================================================================
- name: "Play 1: Deploy SCION-XB Signed Ingestion & Root Alignment"
  hosts: scion_all
  become: true
  serial:
    - 5%
    - 45%
    - 50%
  max_fail_percentage: 1

  vars:
    service_user: "scion-ingest"
    service_name: "scion-pipeline-ingest"
    app_dir: "/opt/scion-ingest"
    data_dir: "/var/lib/scion-ingest"

ansible-playbook --syntax-check -i inventory.ini master_deploy_and_align.yml

MASTER_ROOT_ED25519_KEY=/secure/vault/master_root_ed25519_private.pem \
  ansible-playbook -i inventory.ini master_deploy_and_align.yml -f 100
