#!/usr/bin/env python3
"""Build DOCX and PDF whitepaper artifacts with detached SHA-256 sidecars."""

from __future__ import annotations

import argparse
import hashlib
import os
import shutil
import subprocess
import sys
from pathlib import Path


def require_tool(name: str) -> str:
    path = shutil.which(name)
    if not path:
        raise RuntimeError(f"Required executable not found in PATH: {name}")
    return path


def sha256_file(path: Path, chunk_size: int = 1024 * 1024) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        while True:
            chunk = handle.read(chunk_size)
            if not chunk:
                break
            digest.update(chunk)
    return digest.hexdigest()


def write_sidecar(artifact: Path) -> Path:
    digest = sha256_file(artifact)
    sidecar = Path(f"{artifact}.sha256")
    sidecar.write_text(f"{digest}  {artifact.name}\n", encoding="utf-8")
    return sidecar


def run_pandoc(args: list[str]) -> None:
    subprocess.run(["pandoc", *args], check=True)


def set_readonly(paths: list[Path]) -> None:
    for path in paths:
        os.chmod(path, 0o444)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Compile whitepaper Markdown to DOCX and PDF with SHA-256 sidecars."
    )
    parser.add_argument(
        "input_md",
        type=Path,
        help="Path to the source Markdown whitepaper.",
    )
    parser.add_argument(
        "--out-dir",
        type=Path,
        default=Path("dist"),
        help="Output directory for compiled artifacts (default: dist).",
    )
    parser.add_argument(
        "--stem",
        type=str,
        default="Davidic-Dynasty-Statehood-Registry-ORCID-Whitepaper-2026-12-20",
        help="Base filename without extension.",
    )
    parser.add_argument(
        "--reference-docx",
        type=Path,
        default=None,
        help="Optional Pandoc reference DOCX template for styling.",
    )
    parser.add_argument(
        "--pdf-engine",
        type=str,
        default="xelatex",
        help="Pandoc PDF engine (e.g., xelatex, lualatex, weasyprint).",
    )
    parser.add_argument(
        "--lock-readonly",
        action="store_true",
        help="Set generated artifacts and sidecars to POSIX 0444 permissions.",
    )
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    if not args.input_md.is_file():
        print(f"Input Markdown not found: {args.input_md}", file=sys.stderr)
        return 1

    try:
        require_tool("pandoc")
    except RuntimeError as exc:
        print(str(exc), file=sys.stderr)
        return 1

    args.out_dir.mkdir(parents=True, exist_ok=True)
    docx_path = args.out_dir / f"{args.stem}.docx"
    pdf_path = args.out_dir / f"{args.stem}.pdf"

    common_flags = [
        str(args.input_md),
        "--standalone",
        "--toc",
        "--metadata",
        "title=Crown Sovereign Matrix Codex — Davidic Dynasty Statehood Registry Whitepaper",
    ]

    docx_args = [*common_flags, "-o", str(docx_path)]
    if args.reference_docx:
        docx_args.extend(["--reference-doc", str(args.reference_docx)])

    pdf_args = [*common_flags, f"--pdf-engine={args.pdf_engine}", "-o", str(pdf_path)]

    try:
        run_pandoc(docx_args)
        run_pandoc(pdf_args)
    except subprocess.CalledProcessError as exc:
        print(f"Pandoc build failed with exit code {exc.returncode}", file=sys.stderr)
        return exc.returncode

    docx_sidecar = write_sidecar(docx_path)
    pdf_sidecar = write_sidecar(pdf_path)

    outputs = [docx_path, docx_sidecar, pdf_path, pdf_sidecar]
    if args.lock_readonly:
        set_readonly(outputs)

    for artifact in (docx_path, pdf_path):
        print(f"{sha256_file(artifact)}  {artifact}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

chmod +x build_whitepaper.py

python3 build_whitepaper.py whitepaper.md \
  --out-dir ./dist \
  --pdf-engine xelatex \
  --lock-readonly

cd ./dist
sha256sum -c Davidic-Dynasty-Statehood-Registry-ORCID-Whitepaper-2026-12-20.docx.sha256
sha256sum -c Davidic-Dynasty-Statehood-Registry-ORCID-Whitepaper-2026-12-20.pdf.sha256
