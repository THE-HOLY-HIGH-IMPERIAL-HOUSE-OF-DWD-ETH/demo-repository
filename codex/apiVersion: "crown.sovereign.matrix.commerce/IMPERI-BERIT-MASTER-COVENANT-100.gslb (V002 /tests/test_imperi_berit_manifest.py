import hashlib
import json
import re
from pathlib import Path
import pytest
from jsonschema import Draft202012Validator

MANIFEST_PATH = Path("manifests/IMPERI-BERIT-MASTER-COVENANT-100.json")

MANIFEST_SCHEMA = {
    "$schema": "https://json-schema.org/draft/2020-12/schema",
    "type": "object",
    "required": [
        "spec_id", "version", "profile", "authority", "enclave",
        "anchors", "topology", "treasury", "allodial_hierarchy",
        "pos_receipt", "audit_flags"
    ],
    "properties": {
        "spec_id": {"const": "IMPERI-BERIT-MASTER-COVENANT-100.gslb"},
        "version": {"const": "V002 // FINAL"},
        "profile": {"const": "v2026.003-PROD"},
        "authority": {
            "type": "object",
            "required": ["name", "orcid", "gleif_lei"],
            "properties": {
                "orcid": {"type": "string", "pattern": r"^\d{4}-\d{4}-\d{4}-\d{3}[\dX]$"},
                "gleif_lei": {"type": "string", "pattern": r"^[A-Z0-9]{20}$"}
            }
        },
        "enclave": {
            "type": "object",
            "required": ["id", "coordinates"],
            "properties": {
                "id": {"const": "HQ-BASE-01"},
                "coordinates": {
                    "type": "object",
                    "required": ["lat", "lon"],
                    "properties": {
                        "lat": {"type": "number", "minimum": -90, "maximum": 90},
                        "lon": {"type": "number", "minimum": -180, "maximum": 180}
                    }
                }
            }
        },
        "anchors": {
            "type": "object",
            "required": ["did", "root_smart_contract", "ipfs_cidv1_pdf_raw", "state_flags"],
            "properties": {
                "did": {"type": "string", "pattern": r"^did:key:z[1-9A-HJ-NP-Za-km-z]+$"},
                "root_smart_contract": {"type": "string", "pattern": r"^0x[a-fA-F0-9]{40}$"},
                "state_flags": {"type": "array", "minItems": 4}
            }
        }
    }
}


@pytest.fixture(scope="module")
def manifest() -> dict:
    assert MANIFEST_PATH.exists(), f"Missing manifest at {MANIFEST_PATH}"
    return json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))


def test_draft_2020_12_schema_compliance(manifest: dict) -> None:
    validator = Draft202012Validator(MANIFEST_SCHEMA)
    errors = sorted(validator.iter_errors(manifest), key=lambda e: e.path)
    assert not errors, f"Schema validation failed: {[e.message for e in errors]}"


def test_enclave_and_authority_parity(manifest: dict) -> None:
    assert manifest["authority"]["orcid"] == "0009-0002-7219-1363"
    assert manifest["authority"]["gleif_lei"] == "506700GE1G29325QX363"
    assert manifest["pos_receipt"]["corporate_keri_root_lei"] == manifest["authority"]["gleif_lei"]
    assert "21784" in manifest["enclave"]["address"]
    assert manifest["enclave"]["coordinates"] == {"lat": 39.3522, "lon": -76.9631}


def test_topology_node_and_sector_invariants(manifest: dict) -> None:
    topo = manifest["topology"]
    assert topo["nodes_primary"] + topo["nodes_auxiliary"] == topo["nodes_total"] == 60000
    assert topo["sectors"] == [f"S{i:02d}" for i in range(1, 13)]
    assert len(topo["operational_layers"]) == 4
    assert set(topo["settlement_rails"]) == {"QR", "SMS", "CHIP_SCAN", "ONE_SCAN"}


def test_treasury_daily_scale_math(manifest: dict) -> None:
    treasury = manifest["treasury"]
    nodes_primary = manifest["topology"]["nodes_primary"]
    expected_aggregate = nodes_primary * treasury["per_node_daily_usd"]
    assert pytest.approx(treasury["aggregate_daily_usd"], rel=1e-9) == expected_aggregate
    assert treasury["credential"]["format"] == "jwt_vc_json"
    assert treasury["credential"]["id"] == "Gold_Silver_Covenant"


def test_pos_receipt_integrity(manifest: dict) -> None:
    receipt = manifest["pos_receipt"]
    assert receipt["seed"] == "MD-21784-V5"
    assert receipt["universal_pan"] == "881F"
    assert re.fullmatch(r"[0-9A-F]{64}", receipt["sha256"]), "Receipt SHA-256 must be 64 uppercase hex chars"


def test_known_pdf_audit_flags_documented(manifest: dict) -> None:
    """Ensure raw PDF anomalies remain explicitly quarantined in audit_flags until remediated."""
    flags = manifest["audit_flags"]
    cid = manifest["anchors"]["ipfs_cidv1_pdf_raw"]

    # Base32lower strictly forbids '1'; verify the quarantine flag tracks index 35
    assert cid[35] == "1"
    assert flags["cidv1_ambiguous_char_index_35"] == "1"

    # Verify non-hex characters ('t', 'x') in Levels 1-3 raw tokens are tracked
    hierarchy = {item["level"]: item.get("raw_token", "") for item in manifest["allodial_hierarchy"]}
    non_hex_levels = [
        lvl for lvl in (1, 2, 3)
        if not re.fullmatch(r"[0-9a-fA-F]+", hierarchy[lvl])
    ]
    assert non_hex_levels == flags["non_hex_tokens_levels"] == [1, 2, 3]
    assert "ISO-17422" in manifest["topology"]["schema_labels_pdf_raw"]


def test_detached_sha256_sidecar_if_present() -> None:
    sidecar = Path(f"{MANIFEST_PATH}.sha256")
    if sidecar.exists():
        expected_digest = sidecar.read_text(encoding="utf-8").strip().split()[0]
        actual_digest = hashlib.sha256(MANIFEST_PATH.read_bytes()).hexdigest()
        assert actual_digest == expected_digest
