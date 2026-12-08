#!/usr/bin/env python3
"""
Deterministic JSON-LD N-Quads (URDNA2015 / RDFC-1.0), JCS SHA-256 & Ed25519
Signature Verification Wrapper for CSMC-WP-CERT-2026-003-PROD.

Dependencies:
  pip install pyld cryptography
"""

import argparse
import base64
import hashlib
import json
from pathlib import Path

try:
    from pyld import jsonld
    HAS_PYLD = True
except ImportError:
    HAS_PYLD = False

try:
    from cryptography.hazmat.primitives import serialization
    from cryptography.hazmat.primitives.asymmetric.ed25519 import (
        Ed25519PrivateKey,
        Ed25519PublicKey,
    )
    HAS_CRYPTOGRAPHY = True
except ImportError:
    HAS_CRYPTOGRAPHY = False


def canonicalize_jcs(data: dict) -> bytes:
    """Deterministic JSON Canonicalization (sorted keys, compact UTF-8)."""
    return json.dumps(
        data,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
    ).encode("utf-8")


def canonicalize_nquads(data: dict) -> str:
    """W3C RDF Dataset Canonicalization (URDNA2015) -> canonical N-Quads."""
    if not HAS_PYLD:
        raise RuntimeError("pyld is not installed. Run: pip install pyld")
    return jsonld.normalize(
        data,
        {"algorithm": "URDNA2015", "format": "application/n-quads"},
    )


def compute_digests(doc: dict) -> dict:
    """Verify ASCII diagram SHA-256 and compute JCS + optional URDNA2015 SHA-256."""
    diag_block = doc["spec"]["topologyDiagram"]
    actual_diag_sha256 = hashlib.sha256(
        diag_block["asciiArt"].encode("utf-8")
    ).hexdigest()
    expected_diag_sha256 = diag_block["diagramSha256"]

    if actual_diag_sha256 != expected_diag_sha256:
        raise ValueError(
            f"ASCII diagram digest mismatch: {actual_diag_sha256} != {expected_diag_sha256}"
        )

    jcs_bytes = canonicalize_jcs(doc)
    jcs_sha256 = hashlib.sha256(jcs_bytes).hexdigest()

    result = {
        "diagramSha256": actual_diag_sha256,
        "jcsSha256": jcs_sha256,
        "canonicalPayloadBytes": jcs_bytes,
    }

    if HAS_PYLD:
        nquads = canonicalize_nquads(doc)
        nquads_bytes = nquads.encode("utf-8")
        result["nquads"] = nquads
        result["nquadsQuadCount"] = len([line for line in nquads.splitlines() if line.strip()])
        result["urdna2015Sha256"] = hashlib.sha256(nquads_bytes).hexdigest()
        result["canonicalPayloadBytes"] = nquads_bytes

    return result


def generate_ed25519_keypair() -> tuple[bytes, bytes]:
    """Generate a fresh Ed25519 keypair in PEM format."""
    if not HAS_CRYPTOGRAPHY:
        raise RuntimeError("cryptography is not installed. Run: pip install cryptography")
    priv_key = Ed25519PrivateKey.generate()
    pub_key = priv_key.public_key()
    priv_pem = priv_key.private_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PrivateFormat.PKCS8,
        encryption_algorithm=serialization.NoEncryption(),
    )
    pub_pem = pub_key.public_bytes(
        encoding=serialization.Encoding.PEM,
        format=serialization.PublicFormat.SubjectPublicKeyInfo,
    )
    return priv_pem, pub_pem


def sign_payload(payload_bytes: bytes, private_key_pem: bytes) -> str:
    """Sign canonical payload bytes with Ed25519 and return base64 signature."""
    if not HAS_CRYPTOGRAPHY:
        raise RuntimeError("cryptography is not installed. Run: pip install cryptography")
    priv_key = serialization.load_pem_private_key(private_key_pem, password=None)
    if not isinstance(priv_key, Ed25519PrivateKey):
        raise TypeError("Private key is not an Ed25519 key.")
    sig = priv_key.sign(payload_bytes)
    return base64.b64encode(sig).decode("ascii")


def verify_signature(payload_bytes: bytes, signature_b64: str, public_key_pem: bytes) -> bool:
    """Verify a base64 Ed25519 signature over canonical payload bytes."""
    if not HAS_CRYPTOGRAPHY:
        raise RuntimeError("cryptography is not installed. Run: pip install cryptography")
    pub_key = serialization.load_pem_public_key(public_key_pem)
    if not isinstance(pub_key, Ed25519PublicKey):
        raise TypeError("Public key is not an Ed25519 key.")
    sig = base64.b64decode(signature_b64.encode("ascii"))
    try:
        pub_key.verify(sig, payload_bytes)
        return True
    except Exception:
        return False


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Verify CSMC-WP-CERT-2026-003-PROD JSON-LD digests and Ed25519 signatures."
    )
    parser.add_argument(
        "jsonld_file",
        nargs="?",
        default="CSMC-WP-CERT-2026-003-PROD.jsonld",
        help="Path to JSON-LD document",
    )
    parser.add_argument(
        "--keygen",
        action="store_true",
        help="Generate an ephemeral Ed25519 keypair and write keypair_private.pem & keypair_public.pem",
    )
    parser.add_argument(
        "--sign-key",
        type=str,
        help="Path to Ed25519 private key PEM to sign the canonical payload",
    )
    parser.add_argument(
        "--sig-out",
        type=str,
        default="CSMC-WP-CERT-2026-003-PROD.sig.json",
        help="Output path for signature envelope JSON when --sign-key is used",
    )
    parser.add_argument(
        "--verify-sig",
        type=str,
        help="Path to signature envelope JSON to verify",
    )
    parser.add_argument(
        "--pub-key",
        type=str,
        help="Path to Ed25519 public key PEM for verification",
    )
    args = parser.parse_args()

    if args.keygen:
        priv_pem, pub_pem = generate_ed25519_keypair()
        Path("keypair_private.pem").write_bytes(priv_pem)
        Path("keypair_public.pem").write_bytes(pub_pem)
        print("[OK] Generated keypair_private.pem and keypair_public.pem")
        return

    doc = json.loads(Path(args.jsonld_file).read_text(encoding="utf-8"))
    digests = compute_digests(doc)

    print(f"[OK] ASCII Diagram SHA-256 : {digests['diagramSha256']}")
    print(f"[OK] JCS UTF-8 SHA-256     : {digests['jcsSha256']}")
    if "urdna2015Sha256" in digests:
        print(f"[OK] N-Quads Count         : {digests['nquadsQuadCount']}")
        print(f"[OK] URDNA2015 SHA-256     : {digests['urdna2015Sha256']}")
    else:
        print("[WARN] 'pyld' not installed; using JCS payload for signing/verification.")

    if args.sign_key:
        priv_pem = Path(args.sign_key).read_bytes()
        sig_b64 = sign_payload(digests["canonicalPayloadBytes"], priv_pem)
        envelope = {
            "certificateId": doc["metadata"]["certificateId"],
            "algorithm": "Ed25519",
            "canonicalization": "URDNA2015-NQuads" if "urdna2015Sha256" in digests else "RFC8785-JCS",
            "digestSha256": digests.get("urdna2015Sha256", digests["jcsSha256"]),
            "signatureBase64": sig_b64,
        }
        Path(args.sig_out).write_text(json.dumps(envelope, indent=2), encoding="utf-8")
        print(f"[OK] Wrote signature envelope to {args.sig_out}")

    if args.verify_sig:
        if not args.pub_key:
            raise SystemExit("--pub-key is required with --verify-sig")
        envelope = json.loads(Path(args.verify_sig).read_text(encoding="utf-8"))
        pub_pem = Path(args.pub_key).read_bytes()
        valid = verify_signature(
            digests["canonicalPayloadBytes"],
            envelope["signatureBase64"],
            pub_pem,
        )
        print(f"[{'OK' if valid else 'FAIL'}] Ed25519 Signature Valid: {valid}")
        if not valid:
            raise SystemExit(1)


if __name__ == "__main__":
    main()
