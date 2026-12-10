#!/usr/bin/env python3
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator


EXPECTED_RAILS = {"QR", "SMS", "CHIP_SCAN", "ONE_SCAN"}
LEI_PATTERN = re.compile(r"^[A-Z0-9]{18}[0-9]{2}$")
ISO3166_ALPHA2_PATTERN = re.compile(r"^[A-Z]{2}$")
ISO20022_PATTERN = re.compile(r"^(pain|pacs|camt)\.[0-9]{3}\.[0-9]{3}\.[0-9]{2}$")
HEX64_PATTERN = re.compile(r"^[0-9a-f]{64}$")


def load_structured_file(path: Path) -> tuple[dict, bytes]:
    raw_bytes = path.read_bytes()
    text = raw_bytes.decode("utf-8")
    suffix = path.suffix.lower()
    if suffix == ".json":
        data = json.loads(text)
        if not isinstance(data, dict):
            raise ValueError(f"Expected top-level JSON object in {path}")
        return data, raw_bytes
    if suffix in {".yaml", ".yml"}:
        data = yaml.safe_load(text)
        if not isinstance(data, dict):
            raise ValueError(f"Expected top-level YAML mapping in {path}")
        return data, raw_bytes
    raise ValueError(f"Unsupported file extension '{path.suffix}' for {path}")


def validate_international_compliance(payload: dict) -> list[str]:
    errors: list[str] = []

    if payload.get("alerting", {}).get("smtp_alerts_enabled") is not False:
        errors.append("alerting.smtp_alerts_enabled: must be false")

    entity = payload.get("entity_identity", {})
    lei = entity.get("iso_17442_lei", "")
    if not isinstance(lei, str) or not LEI_PATTERN.match(lei):
        errors.append("entity_identity.iso_17442_lei: must match 20-character ISO 17442 pattern")

    binding = payload.get("cryptographic_binding", {})
    for digest_field in ("canonical_json_sha256", "ed25519_public_key_hex"):
        val = binding.get(digest_field, "")
        if not isinstance(val, str) or not HEX64_PATTERN.match(val):
            errors.append(f"cryptographic_binding.{digest_field}: must be 64 lowercase hex characters")

    intl = payload.get("international_compliance")
    if not isinstance(intl, dict):
        errors.append("international_compliance: missing required object")
        return errors

    jur = intl.get("jurisdiction_scope", {})
    if jur.get("home_enclave") != "MD ENCLAVE 21784":
        errors.append("international_compliance.jurisdiction_scope.home_enclave: must be 'MD ENCLAVE 21784'")

    countries = jur.get("allowed_iso3166_alpha2", [])
    if not isinstance(countries, list) or not countries:
        errors.append("international_compliance.jurisdiction_scope.allowed_iso3166_alpha2: must be a non-empty list")
    else:
        for code in countries:
            if not isinstance(code, str) or not ISO3166_ALPHA2_PATTERN.match(code):
                errors.append(
                    f"international_compliance.jurisdiction_scope.allowed_iso3166_alpha2: invalid code '{code}'"
                )
        if len(countries) != len(set(countries)):
            errors.append(
                "international_compliance.jurisdiction_scope.allowed_iso3166_alpha2: duplicate country codes found"
            )

    aml = intl.get("sanctions_and_aml", {})
    for flag in ("fatf_travel_rule_enabled", "counterparty_lei_required", "uetr_traceability"):
        if aml.get(flag) is not True:
            errors.append(f"international_compliance.sanctions_and_aml.{flag}: must be true")

    audit = intl.get("audit_immutability", {})
    if audit.get("worm_ledger_enabled") is not True:
        errors.append("international_compliance.audit_immutability.worm_ledger_enabled: must be true")
    if audit.get("validity_policy") != "PERPETUAL":
        errors.append("international_compliance.audit_immutability.validity_policy: must be 'PERPETUAL'")

    return errors


def validate_installment(payload: dict, schema: dict | None = None) -> list[str]:
    errors: list[str] = []

    if schema is not None:
        Draft202012Validator.check_schema(schema)
        validator = Draft202012Validator(schema)
        for err in sorted(validator.iter_errors(payload), key=lambda e: list(e.path)):
            loc = ".".join(str(p) for p in err.path) or "<root>"
            errors.append(f"{loc}: {err.message}")

    rails = payload.get("settlement_rails")
    if not isinstance(rails, list):
        errors.append("settlement_rails: must be a list")
    else:
        rail_ids = [r.get("rail_id") for r in rails if isinstance(r, dict)]
        if len(rail_ids) != len(set(rail_ids)):
            errors.append("settlement_rails: duplicate rail_id entries found")
        if set(rail_ids) != EXPECTED_RAILS:
            missing = sorted(EXPECTED_RAILS - set(rail_ids))
            extra = sorted(set(rail_ids) - EXPECTED_RAILS)
            errors.append(
                f"settlement_rails: rail set mismatch (missing={missing}, extra={extra})"
            )
        for idx, rail in enumerate(rails):
            if not isinstance(rail, dict):
                continue
            msgs = rail.get("iso20022_messages", [])
            if not isinstance(msgs, list) or not msgs:
                errors.append(f"settlement_rails[{idx}].iso20022_messages: must be non-empty list")
            else:
                for msg in msgs:
                    if not isinstance(msg, str) or not ISO20022_PATTERN.match(msg):
                        errors.append(
                            f"settlement_rails[{idx}].iso20022_messages: invalid ISO 20022 message '{msg}'"
                        )

    errors.extend(validate_international_compliance(payload))
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Validate a Davidic Dynasty JSON/YAML manifest including international compliance controls."
    )
    parser.add_argument("payload", type=Path, help="Path to JSON or YAML manifest file")
    parser.add_argument(
        "--schema",
        type=Path,
        default=None,
        help="Optional path to JSON or YAML Draft 2020-12 schema file",
    )
    args = parser.parse_args()

    try:
        schema, _ = load_structured_file(args.schema) if args.schema else (None, b"")
        payload, raw_bytes = load_structured_file(args.payload)
    except Exception as exc:
        print(f"ERROR: failed to load input file: {exc}", file=sys.stderr)
        return 2

    errors = validate_installment(payload, schema=schema)
    if errors:
        print("VALIDATION: FAIL")
        for msg in errors:
            print(f"  - {msg}")
        return 1

    canonical_bytes = json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    intl_jur = payload["international_compliance"]["jurisdiction_scope"]
    report = {
        "status": "PASS",
        "installment_id": payload.get("installment_id"),
        "enclave": payload.get("enclave"),
        "hub": payload.get("hub", {}).get("id"),
        "iso_17442_lei": payload.get("entity_identity", {}).get("iso_17442_lei"),
        "iso_in22_profile": payload.get("routing_compliance", {}).get("iso_in22_profile"),
        "cross_border_mode": intl_jur.get("cross_border_mode"),
        "allowed_jurisdictions": intl_jur.get("allowed_iso3166_alpha2"),
        "raw_payload_sha256": hashlib.sha256(raw_bytes).hexdigest(),
        "canonical_json_sha256": hashlib.sha256(canonical_bytes).hexdigest(),
        "rails_verified": [r["rail_id"] for r in payload["settlement_rails"]],
    }
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
