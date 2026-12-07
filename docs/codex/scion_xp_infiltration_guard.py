#!/usr/bin/env python3
"""
SCION-XP frame and control-message validator enforcing Ed25519 (EdDSA)
verification and explicit rejection of unverified or hostile payloads.
"""

from dataclasses import dataclass
import json
import re
from typing import Any

from cryptography.hazmat.primitives.asymmetric import ed25519

from verify_xp_credentials import verify_compact_jws_eddsa

ISD_AS_RE = re.compile(r"^[1-9][0-9]*-[0-9a-fA-F:]+$")
DEFAULT_BLOCKED_TOKENS = (
    "obliteratus",
    "stealth-ai-infiltrator",
    "prompt-injection-override",
    "untrusted-cipher-tunnel",
)


@dataclass
class GuardDecision:
    allowed: bool
    reason_code: str
    detail: str


def validate_scion_path(path_spec: str, allowed_paths: set[str]) -> tuple[bool, str]:
    if not isinstance(path_spec, str) or not path_spec.strip():
        return False, "MISSING_SCION_PATH"
    hops = [hop.strip() for hop in path_spec.split(">") if hop.strip()]
    if not hops:
        return False, "EMPTY_SCION_HOPS"
    for hop in hops:
        if not ISD_AS_RE.match(hop):
            return False, f"INVALID_ISD_AS_FORMAT:{hop}"
    if allowed_paths and not any(hop in allowed_paths for hop in hops):
        return False, "UNAUTHORIZED_ISD_AS_ROUTE"
    return True, "SCION_PATH_OK"


def scan_payload_for_threats(raw_payload: bytes | str, blocked_tokens: tuple[str, ...] = DEFAULT_BLOCKED_TOKENS) -> tuple[bool, str]:
    if isinstance(raw_payload, bytes):
        text_probe = raw_payload.decode("utf-8", errors="ignore").lower()
        size = len(raw_payload)
    else:
        text_probe = raw_payload.lower()
        size = len(raw_payload.encode("utf-8"))

    if size == 0:
        return False, "EMPTY_PAYLOAD"
    if size > 65536:
        return False, "PAYLOAD_EXCEEDS_MAX_FRAME_BYTES"

    for token in blocked_tokens:
        if token.lower() in text_probe:
            return False, f"BLOCKED_THREAT_SIGNATURE:{token}"

    return True, "PAYLOAD_SCAN_OK"


def evaluate_scion_xp_envelope(
    envelope: dict[str, Any],
    public_key: ed25519.Ed25519PublicKey,
    allowed_paths: set[str] | None = None,
) -> GuardDecision:
    if not isinstance(envelope, dict):
        return GuardDecision(False, "INVALID_ENVELOPE", "Envelope must be a JSON object")

    scion_path = envelope.get("scion_path", "")
    path_ok, path_reason = validate_scion_path(scion_path, allowed_paths or set())
    if not path_ok:
        return GuardDecision(False, path_reason, f"Rejected SCION path: {scion_path!r}")

    payload_obj = envelope.get("payload")
    serialized = json.dumps(payload_obj, separators=(",", ":"), ensure_ascii=False) if isinstance(payload_obj, (dict, list)) else str(payload_obj or "")
    scan_ok, scan_reason = scan_payload_for_threats(serialized)
    if not scan_ok:
        return GuardDecision(False, scan_reason, f"Payload rejected by scanner: {scan_reason}")

    jws = envelope.get("ed25519_jws")
    if not isinstance(jws, str) or not jws.strip():
        return GuardDecision(False, "MISSING_ED25519_JWS", "Control or SCION-XP frame lacks compact Ed25519 JWS")

    sig_ok, sig_msg, _ = verify_compact_jws_eddsa(jws.strip(), public_key)
    if not sig_ok:
        return GuardDecision(False, "INVALID_ED25519_SIGNATURE", sig_msg)

    return GuardDecision(True, "VERIFIED_SCION_XP_ED25519", "SCION path, payload scan, and Ed25519 signature verified")
