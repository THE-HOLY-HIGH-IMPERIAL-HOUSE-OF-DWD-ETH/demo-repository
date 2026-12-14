@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title Davidic Dynasty Covenant Compendium v2 - Offline Verification
echo ================================================================================
echo  DAVIDIC DYNASTY COVENANT COMPENDIUM v2 - OFFLINE VERIFICATION LAUNCHER
echo ================================================================================
echo.
if not exist "verify_compendium.ps1" (
    echo [ERROR] verify_compendium.ps1 not found in: %~dp0
    echo Please ensure verify_compendium.bat is in the same folder as verify_compendium.ps1.
    echo.
    pause
    exit /b 1
)
where pwsh >nul 2>&1
if %errorlevel%==0 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0verify_compendium.ps1" %*
) else (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0verify_compendium.ps1" %*
)
set "EXITCODE=%errorlevel%"
echo.
if %EXITCODE%==0 (
    echo [STATUS] ALL COMPENDIUM CHECKSUMS AND SIGNATURES VERIFIED.
) else (
    echo [STATUS] VERIFICATION EXITED WITH CODE %EXITCODE%.
)
echo.
pause
exit /b %EXITCODE%
