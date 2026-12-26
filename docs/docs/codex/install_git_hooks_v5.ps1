#Requires -Version 5.1
<#
.SYNOPSIS
  HQ-BASE-01 Sovereign Matrix v5 — One-Command Windows Git Hook Installer
#>
$ErrorActionPreference = "Stop"

$RepoRoot = (& git rev-parse --show-toplevel).Trim()
if (-not $RepoRoot) { throw "[ERROR] Not inside a Git repository." }

& git -C $RepoRoot config core.autocrlf false
& git -C $RepoRoot config core.eol lf

$HookPath = Join-Path $RepoRoot ".git\hooks\pre-commit"
$HookScript = @'
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "${REPO_ROOT}"

MASTER_ZIP="HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip"
TRUST_PRINCIPAL="crown.sovereign.matrix.pos.2026"

echo "=== [PRE-COMMIT 1/3] Checking Line-Ending Discipline ==="
for f in *.sh *.ps1 *.yml *.md *.txt allowed_signers .gitattributes; do
  if [[ -f "$f" ]] && grep -q $'\r' "$f"; then
    echo "[BLOCKED] CRLF line ending detected in LF-enforced file: $f" >&2
    exit 1
  fi
done
echo "[PASS] Strict LF verified."

echo "=== [PRE-COMMIT 2/3] Verifying Ed25519 Trust Anchor ==="
if [[ -f "allowed_signers" ]]; then
  if ! grep -q "${TRUST_PRINCIPAL}" allowed_signers || ! grep -q "ssh-ed25519" allowed_signers; then
    echo "[BLOCKED] allowed_signers missing valid ${TRUST_PRINCIPAL} Ed25519 entry." >&2
    exit 1
  fi
  echo "[PASS] Trust anchor verified."
fi

echo "=== [PRE-COMMIT 3/3] Auditing Master ZIP Container ==="
if [[ -f "${MASTER_ZIP}" ]]; then
  bash ./verify_v5_master.sh .
else
  echo "[SKIP] ${MASTER_ZIP} not present in working tree."
fi

echo "[PRE-COMMIT PASS] Ready to commit."
'@

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$NormalizedLf = ($HookScript -replace "`r`n", "`n") + "`n"
[System.IO.File]::WriteAllText($HookPath, $NormalizedLf, $Utf8NoBom)

Write-Host "[PASS] Installed $HookPath (UTF-8 no BOM, LF) and locked core.autocrlf=false." -ForegroundColor Green
