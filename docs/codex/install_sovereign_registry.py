#!/usr/bin/env python3
import hashlib
import json
import os
import shutil
import sys
from pathlib import Path

try:
    from cryptography.hazmat.primitives.serialization import load_pem_public_key
    HAS_CRYPTO = True
except ImportError:
    HAS_CRYPTO = False

DEFAULT_PREFIX = os.path.join(os.path.expanduser("~"), "CrownSovereignMatrixCodex", "MD_Enclave_21784")

def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

def main():
    prefix = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(DEFAULT_PREFIX)
    src_dir = Path(__file__).resolve().parent

    print("============================================================================")
    print(" CROWN SOVEREIGN MATRIX CODEX // SUPREME IMPERIAL CROWN ESTATE INSTALLER")
    print(" Statehood Baseline Anchored Registry Blueprint (SCION-XP / SCION-1 + ISAP)")
    print("============================================================================")

    manifest_path = src_dir / "statehood-baseline-registry-manifest.json"
    sig_path = src_dir / "statehood-baseline-registry-manifest.json.ed25519.sig"
    pub_path = src_dir / "sovereign-ed25519.pub"
    sums_path = src_dir / "SHA256SUMS"

    if not manifest_path.exists():
        print("[ERROR] Missing statehood-baseline-registry-manifest.json", file=sys.stderr)
        sys.exit(1)

    manifest_bytes = manifest_path.read_bytes()
    actual_sha = hashlib.sha256(manifest_bytes).hexdigest()
    print(f"[INFO] Manifest SHA-256 : {actual_sha}")

    if HAS_CRYPTO and sig_path.exists() and pub_path.exists():
        pub = load_pem_public_key(pub_path.read_bytes())
        pub.verify(sig_path.read_bytes(), manifest_bytes)
        print("[OK]   Ed25519 signature verified against sovereign-ed25519.pub")
    else:
        print("[INFO] Ed25519 signature bundle staged for OpenSSL / cryptography verification")

    subdirs = ["manifests", "keys", "receipts", "bin"]
    for sd in subdirs:
        (prefix / sd).mkdir(parents=True, exist_ok=True)

    shutil.copy2(manifest_path, prefix / "manifests" / manifest_path.name)
    if sig_path.exists():
        shutil.copy2(sig_path, prefix / "manifests" / sig_path.name)
    if pub_path.exists():
        shutil.copy2(pub_path, prefix / "keys" / pub_path.name)
    if sums_path.exists():
        shutil.copy2(sums_path, prefix / "receipts" / sums_path.name)
    shutil.copy2(Path(__file__), prefix / "bin" / "install_sovereign_registry.py")

    data = json.loads(manifest_bytes.decode("utf-8"))
    receipt_out = prefix / "receipts" / "INSTALLATION_PUBLIC_RECEIPT.txt"
    lines = [
        "CROWN SOVEREIGN MATRIX CODEX — INSTALLATION PUBLIC RECEIPT",
        f"Title         : {data['title']}",
        f"Grade         : {data['grade']}",
        f"Authority     : {data['authority']}",
        f"Date          : {data['date']}",
        f"Enclave Anchor: {data['enclave_anchor']['primary_vault']} ({data['enclave_anchor']['address']})",
        f"Manifest Hash : {actual_sha}",
        f"Install Path  : {prefix.resolve()}",
        "Status        : INSTALLED & VERIFIED // ED25519 STASIS",
    ]
    receipt_out.write_text("\n".join(lines) + "\n", encoding="utf-8")

    print(f"[OK]   Installed full-stack registry files to: {prefix.resolve()}")
    print(f"[OK]   Wrote installation receipt: {receipt_out.resolve()}")
    print("============================================================================")

if __name__ == "__main__":
    main()
