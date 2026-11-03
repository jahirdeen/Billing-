@echo off
setlocal enabledelayedexpansion
title DEEN Billing - Build Windows Desktop Application
echo ========================================================
echo             DEEN BILLING BUILD SYSTEM
echo      Generate Standalone Windows Desktop Software
echo ========================================================
echo.

cd /d "%~dp0"

:: 1. Detect Python
set "PYTHON_EXE="
if exist "%LOCALAPPDATA%\Python\bin\python.exe" (
    set "PYTHON_EXE=%LOCALAPPDATA%\Python\bin\python.exe"
) else (
    where python >nul 2>&1
    if !errorlevel! equ 0 set "PYTHON_EXE=python"
)

if "%PYTHON_EXE%"=="" (
    echo [ERROR] Python was not found on this system.
    echo Please install Python 3.10+ from python.org
    pause
    exit /b 1
)

echo [1/5] Using Python: %PYTHON_EXE%
%PYTHON_EXE% --version

:: 2. Install Python Build Dependencies
echo.
echo [2/5] Checking and installing Python desktop build dependencies...
%PYTHON_EXE% -m pip install --quiet pywebview pyinstaller
if %errorlevel% neq 0 (
    echo [ERROR] Failed to install pywebview and pyinstaller.
    pause
    exit /b 1
)

:: 3. Build Frontend
echo.
echo [3/5] Building modern React frontend assets...
if exist "frontend" (
    cd frontend
    call npx vite build
    if !errorlevel! neq 0 (
        echo [ERROR] Frontend build failed.
        cd ..
        pause
        exit /b 1
    )
    cd ..
)

:: Copy bundled node.exe if not present
if not exist "nodejs\node.exe" (
    echo Preparing portable node.exe runtime...
    mkdir "nodejs" 2>nul
    if exist "C:\Program Files\nodejs\node.exe" (
        copy "C:\Program Files\nodejs\node.exe" "nodejs\node.exe" >nul
    ) else (
        where node >nul 2>&1
        if !errorlevel! equ 0 (
            for /f "delims=" %%i in ('where node') do (
                if not exist "nodejs\node.exe" copy "%%i" "nodejs\node.exe" >nul
            )
        )
    )
)

:: 4. Build Standalone Desktop Executable with PyInstaller
echo.
echo [4/5] Packaging standalone executable with PyInstaller...
%PYTHON_EXE% -m PyInstaller --noconfirm DEEN_Billing.spec
if %errorlevel% neq 0 (
    echo [ERROR] PyInstaller build failed.
    pause
    exit /b 1
)

:: 5. Compile Windows Installer if Inno Setup is available
echo.
echo [5/5] Checking for Inno Setup compiler...
set "ISCC_EXE="
if exist "C:\Users\jahir\AppData\Local\Programs\Antigravity\resources\app\node_modules\innosetup\bin\ISCC.exe" (
    set "ISCC_EXE=C:\Users\jahir\AppData\Local\Programs\Antigravity\resources\app\node_modules\innosetup\bin\ISCC.exe"
) else if exist "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" (
    set "ISCC_EXE=C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
) else if exist "C:\Program Files\Inno Setup 6\ISCC.exe" (
    set "ISCC_EXE=C:\Program Files\Inno Setup 6\ISCC.exe"
)

if not "%ISCC_EXE%"=="" (
    echo Compiling Windows Installer (DEEN_Billing_Setup.exe)...
    "%ISCC_EXE%" installer.iss
    if !errorlevel! equ 0 (
        echo.
        echo [SUCCESS] Windows Installer created at:
        echo   dist\DEEN_Billing_Setup.exe
    )
) else (
    echo [INFO] Inno Setup compiler not found. Standalone application folder is ready at:
    echo   dist\DEEN Billing\DEEN Billing.exe
)

echo.
echo ========================================================
echo                 BUILD COMPLETE!
echo ========================================================
echo Standalone folder: dist\DEEN Billing\DEEN Billing.exe
if exist "dist\DEEN_Billing_Setup.exe" (
    echo Installer setup:   dist\DEEN_Billing_Setup.exe
)
echo ========================================================
echo.
pause

