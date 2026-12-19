@echo off
setlocal EnableExtensions

cd /d "%~dp0"

if not exist "verify_dominium.ps1" (
    echo [ERROR] verify_dominium.ps1 was not found in "%~dp0".
    echo Place verify_dominium.bat in the same folder as verify_dominium.ps1 and try again.
    pause
    exit /b 1
)

where pwsh >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set "PS_EXE=pwsh"
) else (
    set "PS_EXE=powershell.exe"
)

echo ============================================================================
echo  DOMINIUM EMINENS -- ALLODIAL HIERARCHY RELEASE VERIFICATION LAUNCHER
echo ============================================================================
echo Running verify_dominium.ps1 via %PS_EXE% (-ExecutionPolicy Bypass)...
echo.

"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0verify_dominium.ps1" %*
set "EXIT_CODE=%ERRORLEVEL%"

echo.
if %EXIT_CODE% EQU 0 (
    echo [SUCCESS] All cryptographic signatures and SHA-256 digests verified.
) else (
    echo [FAILED] Verification exited with error code %EXIT_CODE%.
)

echo.
pause
exit /b %EXIT_CODE%
