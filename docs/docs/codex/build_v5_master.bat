@echo off
setlocal EnableExtensions
title HQ-BASE-01 Sovereign Matrix v5 - Windows Master ZIP Builder (v15)

cd /d "%~dp0"

echo ============================================================================
echo  HQ-BASE-01 SOVEREIGN MATRIX v5 - WINDOWS MASTER CONTAINER BUILDER (v15)
echo  Target: HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip
echo ============================================================================
echo.

where pwsh >nul 2>&1
if %ERRORLEVEL%==0 (
    set "PS_CMD=pwsh"
) else (
    set "PS_CMD=powershell.exe"
)

set "SIGN_ARG="
if exist "%~dp0id_ed25519_sovereign" (
    set "SIGN_ARG=-SigningKey "%~dp0id_ed25519_sovereign""
)

"%PS_CMD%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_v5_final_master-v15.ps1" -SourceDir "%~dp0." %SIGN_ARG% %*
if %ERRORLEVEL% neq 0 (
    echo.
    echo [ERROR] Master ZIP build failed with exit code %ERRORLEVEL%.
    pause
    exit /b %ERRORLEVEL%
)

set "OUT_ZIP=%~dp0HQ-BASE-01_Sovereign_Matrix_Bundle_v2026.005_Overlay_v2026.006_UNIFIED_v5_FINAL_MASTER.zip"
if not exist "%OUT_ZIP%.sha256" (
    echo [ERROR] Detached SHA-256 sidecar missing: "%OUT_ZIP%.sha256"
    pause
    exit /b 1
)

echo.
echo [VERIFIED SIDECAR]
type "%OUT_ZIP%.sha256"
echo.
echo [COMPLETE] 33-Entry Master Sovereign ZIP container is ready in:
echo            "%~dp0"
pause
exit /b 0
