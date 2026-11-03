@echo off
title DEEN Billing - Smart Billing. Simple Business.
echo ===================================================
echo             DEEN BILLING SYSTEM
echo        Smart Billing. Simple Business.
echo ===================================================
echo.

:: Windows 7 Compatibility: Allow Node 14-18+ to run on Win7
set NODE_SKIP_PLATFORM_CHECK=1

cd /d "%~dp0backend"

:: Detect Node.js (project local or system PATH)
set "NODE_EXE=node"
if exist "%~dp0nodejs\node.exe" set "NODE_EXE=%~dp0nodejs\node.exe"
if exist "%~dp0backend\node.exe" set "NODE_EXE=%~dp0backend\node.exe"

:: Check if Node is installed/available
%NODE_EXE% -v >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js is not found on this computer.
    echo.
    echo To run on Windows 7:
    echo 1. Download Node.js v14.21.3 (x86 or x64) MSI installer from nodejs.org
    echo    Direct link: https://nodejs.org/dist/v14.21.3/
    echo 2. Or extract portable node.exe into the Project folder.
    echo.
    pause
    exit /b 1
)

echo Starting DEEN Billing Server on http://localhost:5000 ...

:: Check if server is already running on port 5000
netstat -ano | findstr :5000 | findstr LISTENING >nul
if %errorlevel% neq 0 (
    start "DEEN Billing Server" /B %NODE_EXE% src/server.js
    ping 127.0.0.1 -n 3 >nul
)

:: Launch browser in App Mode (Chrome, Edge, or Default Browser)
:: 1. Check Chrome (very common on Windows 7)
if exist "C:\Program Files\Google\Chrome\Application\chrome.exe" (
    start "" "C:\Program Files\Google\Chrome\Application\chrome.exe" --app=http://localhost:5000
    goto done
)
if exist "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe" (
    start "" "C:\Program Files (x86)\Google\Chrome\Application\chrome.exe" --app=http://localhost:5000
    goto done
)
if exist "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe" (
    start "" "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe" --app=http://localhost:5000
    goto done
)

:: 2. Check Edge
if exist "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" (
    start "" "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" --app=http://localhost:5000
    goto done
)
if exist "C:\Program Files\Microsoft\Edge\Application\msedge.exe" (
    start "" "C:\Program Files\Microsoft\Edge\Application\msedge.exe" --app=http://localhost:5000
    goto done
)

:: 3. Check Firefox
if exist "C:\Program Files\Mozilla Firefox\firefox.exe" (
    start "" "C:\Program Files\Mozilla Firefox\firefox.exe" http://localhost:5000
    goto done
)
if exist "C:\Program Files (x86)\Mozilla Firefox\firefox.exe" (
    start "" "C:\Program Files (x86)\Mozilla Firefox\firefox.exe" http://localhost:5000
    goto done
)

:: 4. Fallback to default browser
start http://localhost:5000

:done
echo DEEN Billing launched successfully!
