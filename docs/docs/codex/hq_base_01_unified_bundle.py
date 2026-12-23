#!/usr/bin/env python3
"""Single-file unified bundler for HQ-BASE-01 artifacts and topology receipts."""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import tarfile
from pathlib import Path

BUNDLE_FILES: dict[str, str] = {
    "manifest.json": json.dumps(
        {
            "file": "IMPERI-BERIT-MASTER-COVENANT-100.gslb",
            "version": "003",
            "enclave": {"code": "HQ-BASE-01", "postal_code": "21784"},
            "identifiers": {
                "orcid": "0009-0002-7219-1363",
                "lei": "506700GE1G29325QX363",
                "did": "did:key:z6Mki6puBSmjTUMfV6yJpnVZny5evAYk13JZK7TFXZ2NrrJU",
                "root_smart_contract": "0xEF8aD3361D233Ba0c0D8000333b090F55Ba7FC48",
            },
            "receipts_2026_12_20": {
                "docx": "e1043e758bb599e55851b60901ed325fb69020328a1c3cd8e6b451b400cbe28d",
                "pdf_topology_map": "799227cc560b53b7b92ccce630b5d6dfb14865e6aeeace5d72cdd5460697",
                "pdf_prior_manifest": "799227cc5e0b53b79b2ccce630b5d6e9d6ffb14865e6aaeace5d72cdd5460697",
            },
            "receipts_2026_12_22": {
                "docx": "c8fbe57ec7bf310091ade385a0332c45898bab0bff9dafeca01d8ef660e04aa",
                "pdf": "f767409dc3b1d2f7380903da5d1738f03e2db4333a7cd579161d95233086f9a2ad16e",
                "map_png": "1236f2d44678fcc5567928fab285737462516a7186c55bbbdb4ff44d5cc9a98a",
                "map_gif": "16c0bb2b79c1ddf7675cfd1ab6eaf3c72872f85dc9600724cda741d9765d10",
                "rc1_1_png": "f631595c151026b03079192c8383adc9d14498a363e6b45ab282e7e17c0033a0c",
            },
            "worm_policy": {"isolation": "SERIALIZABLE", "force_rls": True, "posix_mode": "0444", "smtp_alerts_enabled": False},
        },
        indent=2,
    )
    + "\n",
    "migrations/001_covenant_worm_receipts.sql": (
        "CREATE SCHEMA IF NOT EXISTS registry;\n"
        "CREATE TABLE IF NOT EXISTS registry.covenant_manifests (manifest_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), payload_sha256 TEXT NOT NULL, manifest_json JSONB NOT NULL);\n"
        "CREATE TABLE IF NOT EXISTS registry.artifact_receipts (receipt_id UUID PRIMARY KEY DEFAULT gen_random_uuid(), manifest_id UUID REFERENCES registry.covenant_manifests(manifest_id), artifact_filename TEXT NOT NULL, artifact_sha256 TEXT NOT NULL, posix_mode TEXT NOT NULL DEFAULT '0444');\n"
    ),
    "Makefile": "verify:\n\tsha256sum -c SHA256SUMS\n",
}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out-dir", type=Path, default=Path("hq-base-01-unified"))
    ap.add_argument("--archive", type=Path, default=Path("hq-base-01-unified.tar.gz"))
    ap.add_argument("--lock-readonly", action="store_true")
    args = ap.parse_args()

    written: list[Path] = []
    for rel, content in BUNDLE_FILES.items():
        p = args.out_dir / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        if p.exists():
            os.chmod(p, 0o644)
        p.write_text(content, encoding="utf-8")
        written.append(p)

    sums = "\n".join(
        f"{hashlib.sha256(p.read_bytes()).hexdigest()}  {p.relative_to(args.out_dir).as_posix()}"
        for p in sorted(written)
    ) + "\n"
    sums_path = args.out_dir / "SHA256SUMS"
    sums_path.write_text(sums, encoding="utf-8")
    written.append(sums_path)

    with tarfile.open(args.archive, "w:gz") as tf:
        for p in sorted(set(written)):
            ti = tf.gettarinfo(str(p), arcname=f"{args.out_dir.name}/{p.relative_to(args.out_dir).as_posix()}")
            ti.uid = ti.gid = 0
            ti.uname = ti.gname = "root"
            ti.mtime = 0
            with p.open("rb") as fh:
                tf.addfile(ti, fh)

    if args.lock_readonly:
        for p in written:
            os.chmod(p, 0o444)

    print(f"ARCHIVE={args.archive} SHA256={hashlib.sha256(args.archive.read_bytes()).hexdigest()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

python3 hq_base_01_unified_bundle.py --out-dir ./hq-base-01-unified --archive ./hq-base-01-unified.tar.gz --lock-readonly
(cd ./hq-base-01-unified && sha256sum -c SHA256SUMS)
