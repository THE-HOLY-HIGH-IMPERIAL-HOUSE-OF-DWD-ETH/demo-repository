@echo off
setlocal EnableExtensions

cd /d "%~dp0"

set "ZIP_FILE=Davidic_Dynasty_Covenant_Compendium_Bundle-v3.zip"
set "SIDECAR_FILE=Davidic_Dynasty_Covenant_Compendium_Bundle-v3.zip.sha256"
set "EXTRACT_DIR=Davidic_Dynasty_Covenant_Compendium_v3"

echo ================================================================================
echo   DAVIDIC DYNASTY COVENANT COMPENDIUM (v3) - OFFLINE VERIFICATION LAUNCHER
echo ================================================================================
echo.

if exist "%SIDECAR_FILE%" (
    if exist "%ZIP_FILE%" (
        echo [STEP 1] Verifying outer archive SHA-256 against %SIDECAR_FILE%...
        for /f "tokens=1" %%H in (%SIDECAR_FILE%) do set "EXPECTED_HASH=%%H"
        for /f "skip=1 tokens=*" %%A in ('certutil -hashfile "%ZIP_FILE%" SHA256 ^| findstr /v "hash"') do (
            set "ACTUAL_HASH=%%A"
        )
        set "ACTUAL_HASH=%ACTUAL_HASH: =%"
        if /i "%EXPECTED_HASH%"=="%ACTUAL_HASH%" (
            echo [OK] Outer ZIP SHA-256 matches: %ACTUAL_HASH%
        ) else (
            echo [FAIL] Outer ZIP SHA-256 mismatch!
            echo   Expected: %EXPECTED_HASH%
            echo   Actual:   %ACTUAL_HASH%
            pause
            exit /b 1
        )
        echo.
        if not exist "%EXTRACT_DIR%" (
            echo [STEP 2] Extracting %ZIP_FILE% to %EXTRACT_DIR%...
            powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%ZIP_FILE%' -DestinationPath '%EXTRACT_DIR%' -Force"
        )
    )
)

set "PS_SCRIPT="
if exist "verify_compendium.ps1" (
    set "PS_SCRIPT=verify_compendium.ps1"
) else if exist "%EXTRACT_DIR%\verify_compendium.ps1" (
    cd /d "%EXTRACT_DIR%"
    set "PS_SCRIPT=verify_compendium.ps1"
)

if "%PS_SCRIPT%"=="" (
    echo [ERROR] Could not locate verify_compendium.ps1 in current folder or %EXTRACT_DIR%.
    echo         Place verify_compendium.bat alongside %ZIP_FILE% or inside the extracted folder.
    pause
    exit /b 1
)

where pwsh >nul 2>&1
if %errorlevel%==0 (
    echo [STEP 3] Launching %PS_SCRIPT% via PowerShell Core [pwsh]...
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %*
) else (
    echo [STEP 3] Launching %PS_SCRIPT% via Windows PowerShell...
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %*
)

set "EXIT_CODE=%errorlevel%"
echo.
if %EXIT_CODE%==0 (
    echo [STATUS] ALL CHECKS COMPLETED SUCCESSFULLY.
) else (
    echo [STATUS] VERIFICATION EXITED WITH CODE %EXIT_CODE%.
)
pause
exit /b %EXIT_CODE%
