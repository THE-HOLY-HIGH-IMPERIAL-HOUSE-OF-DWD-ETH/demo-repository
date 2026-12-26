#Requires -Version 5.1
<#
.SYNOPSIS
  HQ-BASE-01 Sovereign Matrix v5 Windows PowerShell Master Builder (v15 — 33-Entry Complete)
  Release: v2026.005 / Overlay v2026.006
#>
[CmdletBinding()]
param(
    [string]$SourceDir = ".",
    [string]$SigningKey = ""
)

$ErrorActionPreference = "Stop"

$BundleName = "HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER"
$OutZip     = Join-Path $SourceDir "$BundleName.zip"
$Sidecar    = "$OutZip.sha256"
$Manifest   = "SHA256SUMS_v2026.005-006_v5.txt"
$StageDir   = Join-Path $env:TEMP ("HQBASE01_V5_STAGE_" + [guid]::NewGuid().ToString("N"))

if (Test-Path $OutZip)  { Remove-Item $OutZip -Force }
if (Test-Path $Sidecar) { Remove-Item $Sidecar -Force }
New-Item -ItemType Directory -Path $StageDir -Force | Out-Null

# 32 payload files + Entry 33 (SHA256SUMS_v2026.005-006_v5.txt)
$Artifacts = @(
    "HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v4.zip",
    "pos-release-verify.yml",
    "allowed_signers",
    "bootstrap_ed25519_trust_anchor.sh",
    "HQ-BASE-01_QR_Verification_Card_v4.pdf",
    "HQ-BASE-01_Vault_Custody_Label_v5.pdf",
    "HQ-BASE-01_Execution_Runbook_v5.pdf",
    "HQ-BASE-01_Execution_Runbook_v5-v2.pdf",
    "HQ-BASE-01_Execution_Runbook_v5-v3.pdf",
    "HQ-BASE-01_Execution_Runbook_v5-v4.pdf",
    "HQ-BASE-01_ISO9660_Disc_Insert_v5.pdf",
    "HQ-BASE-01_Optical_Disc_Label_v5.pdf",
    "HQ-BASE-01_Full_Stack_Topology_v5.png",
    "HQ-BASE-01_Full_Stack_Topology_v5.pdf",
    "HQ-BASE-01_Full_Stack_Topology_Saecula_Saeculorum_v5.png",
    "HQ-BASE-01_Full_Stack_Topology_DWD_ETH_v5.png",
    "HQ-BASE-01_Full_Stack_Topology_Animated_v5.gif",
    "Omni_Matrix_Black_Card_UI_Spec_v5.png",
    "Davidic_Dynasty_Crown_Sovereign_Matrix_Whitepaper_v5.pdf",
    "Davidic_Dynasty_Crown_Sovereign_Matrix_Whitepaper_v5.docx",
    "stage_worm_usb_v5.sh",
    "stage_worm_usb_v5.ps1",
    "stage_worm_iso_v5.bat",
    "build_v5_final_master-v15.ps1",
    "build_v5_master.bat",
    "verify_v5_master.sh",
    "verify_v5_master.ps1",
    "verify_v5_master.bat",
    "install_git_hooks_v5.sh",
    "install_git_hooks_v5.ps1",
    ".gitattributes",
    "RELEASE_NOTES_v5.md"
)

Write-Host "=== [1/4] Staging & Hashing 32 Release Artifacts ===" -ForegroundColor Cyan
$ManifestLines = New-Object System.Collections.Generic.List[string]

foreach ($Item in $Artifacts) {
    $SrcPath = Join-Path $SourceDir $Item
    if (-not (Test-Path -LiteralPath $SrcPath)) {
        Remove-Item $StageDir -Recurse -Force -ErrorAction SilentlyContinue
        throw "[ERROR] Missing required artifact in ${SourceDir}: $Item"
    }
    $DstPath = Join-Path $StageDir $Item
    Copy-Item -LiteralPath $SrcPath -Destination $DstPath -Force

    $Hash = (Get-FileHash -LiteralPath $DstPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $ManifestLines.Add("$Hash  $Item")
}

Write-Host "=== [2/4] Writing & Verifying 33-Entry Manifest ($Manifest) ===" -ForegroundColor Cyan
$ManifestPath = Join-Path $StageDir $Manifest
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($ManifestPath, ($ManifestLines -join "`n") + "`n", $Utf8NoBom)

foreach ($Line in $ManifestLines) {
    $Parts = $Line -split '\s{2}', 2
    $Expected = $Parts[0]
    $FileName = $Parts[1]
    $Actual = (Get-FileHash -LiteralPath (Join-Path $StageDir $FileName) -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($Expected -ne $Actual) {
        throw "[ERROR] Checksum verification failed for $FileName"
    }
}
$ManifestSelfHash = (Get-FileHash -LiteralPath $ManifestPath -Algorithm SHA256).Hash.ToLowerInvariant()

Write-Host "=== [3/4] Compressing Unified Master ZIP Container (Including Dotfiles) ===" -ForegroundColor Cyan
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($StageDir, $OutZip, [System.IO.Compression.CompressionLevel]::Optimal, $false)

$ZipHash = (Get-FileHash -LiteralPath $OutZip -Algorithm SHA256).Hash.ToLowerInvariant()
[System.IO.File]::WriteAllText($Sidecar, "$ZipHash  $BundleName.zip`n", $Utf8NoBom)

Write-Host "=== [4/4] Optional Ed25519 Detached Signing ===" -ForegroundColor Cyan
if ($SigningKey -and (Test-Path -LiteralPath $SigningKey) -and (Get-Command ssh-keygen.exe -ErrorAction SilentlyContinue)) {
    & ssh-keygen.exe -Y sign -f $SigningKey -n "file" $OutZip
    if ($LASTEXITCODE -ne 0) { throw "Ed25519 signing failed!" }
    Write-Host "[PASS] Created Ed25519 signature: $OutZip.sig" -ForegroundColor Green
} else {
    Write-Host "[INFO] No -SigningKey supplied; skipped .sig generation." -ForegroundColor Yellow
}

Remove-Item $StageDir -Recurse -Force

Write-Host "==================================================================" -ForegroundColor Green
Write-Host "[PASS] Built Master Container: $OutZip" -ForegroundColor Green
Write-Host "[INFO] 33-Entry Manifest Hash: $ManifestSelfHash" -ForegroundColor Green
Write-Host "[INFO] Master ZIP SHA-256:     $ZipHash" -ForegroundColor Green
Write-Host "==================================================================" -ForegroundColor Green
