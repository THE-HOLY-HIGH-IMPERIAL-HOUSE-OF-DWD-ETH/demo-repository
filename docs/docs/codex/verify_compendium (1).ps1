$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

$ZipFile = "Davidic_Dynasty_Covenant_Compendium_Bundle-v2.zip"
$ZipSidecar = "$ZipFile.sha256"
$Manifest = "SHA256SUMS"
$SigFile = "SHA256SUMS.ed25519.sig"
$PubFile = "SHA256SUMS.ed25519.pub"
$ExtractDir = "verified_compendium_extracted"

Write-Host "=== Davidic Dynasty Covenant Compendium v2 Verification ===" -ForegroundColor Cyan

# Step 1: Verify Ed25519 signature over SHA256SUMS
if ((Test-Path $Manifest) -and (Test-Path $SigFile) -and (Test-Path $PubFile)) {
    $OpenSsl = Get-Command openssl -ErrorAction SilentlyContinue
    if ($null -ne $OpenSsl) {
        Write-Host "[1/3] Verifying Ed25519 signature ($SigFile) against $PubFile..."
        & openssl pkeyutl -verify -pubin -inkey $PubFile -rawin -in $Manifest -sigfile $SigFile
        if ($LASTEXITCODE -ne 0) {
            throw "Ed25519 signature verification failed!"
        }
    } elseif (Get-Command python -ErrorAction SilentlyContinue) {
        Write-Host "[1/3] Verifying Ed25519 signature via Python cryptography..."
        $PyCode = @"
from cryptography.hazmat.primitives import serialization
pub = serialization.load_pem_public_key(open('$PubFile','rb').read())
pub.verify(open('$SigFile','rb').read(), open('$Manifest','rb').read())
print('Signature Verified Successfully')
"@
        & python -c $PyCode
        if ($LASTEXITCODE -ne 0) {
            throw "Ed25519 signature verification failed!"
        }
    } else {
        throw "Neither OpenSSL nor Python with cryptography was found to verify Ed25519 signature."
    }
} else {
    throw "Missing $Manifest, $SigFile, or $PubFile."
}

# Step 2: Verify ZIP archive if present alongside script
if (Test-Path $ZipFile) {
    if (Test-Path $ZipSidecar) {
        Write-Host "[2/3] Verifying ZIP archive checksum ($ZipSidecar)..."
        $ExpectedZip = ((Get-Content $ZipSidecar -Raw).Trim() -split "\s+")[0].ToLower()
        $ActualZip = (Get-FileHash -Algorithm SHA256 $ZipFile).Hash.ToLower()
        if ($ExpectedZip -ne $ActualZip) {
            throw "ZIP checksum mismatch! Expected $ExpectedZip, got $ActualZip"
        }
        Write-Host "OK: $ZipFile ($ActualZip)" -ForegroundColor Green
    }
    Write-Host "[3/3] Extracting $ZipFile to .\$ExtractDir and auditing contents..."
    if (Test-Path $ExtractDir) { Remove-Item -Recurse -Force $ExtractDir }
    Expand-Archive -Path $ZipFile -DestinationPath $ExtractDir -Force
    $TargetDir = $ExtractDir
} else {
    Write-Host "[2/3] Running inside extracted bundle directory; auditing local artifacts..."
    $TargetDir = "."
}

Get-Content $Manifest | ForEach-Object {
    $Line = $_.Trim()
    if ([string]::IsNullOrWhiteSpace($Line)) { return }
    $Parts = $Line -split "\s+", 2
    $ExpectedHash = $Parts[0].ToLower()
    $RelFile = $Parts[1].TrimStart("*")
    $FullPath = Join-Path $TargetDir $RelFile
    if (-not (Test-Path $FullPath)) {
        throw "Missing artifact: $FullPath"
    }
    $ActualHash = (Get-FileHash -Algorithm SHA256 $FullPath).Hash.ToLower()
    if ($ExpectedHash -ne $ActualHash) {
        throw "Checksum mismatch for $RelFile! Expected $ExpectedHash, got $ActualHash"
    }
    Write-Host "VERIFIED: $RelFile ($ActualHash)" -ForegroundColor Green
}

Write-Host "=== ALL SIGNATURES AND CHECKSUMS VERIFIED SUCCESSFULLY ===" -ForegroundColor Cyan
