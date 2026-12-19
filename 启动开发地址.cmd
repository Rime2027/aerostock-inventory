@echo off
setlocal
set "PORT=1818"
if not "%~1"=="" set "PORT=%~1"
title AeroStock - Dev 127.0.0.1:%PORT%
set "WEB=%~dp0buildadmin\web"

if not exist "%WEB%\node_modules" (
  echo [ERROR] Frontend dependencies are not installed in buildadmin\web.
  pause
  exit /b 1
)

echo.
echo ============================================================
echo   AeroStock v1.0 - Dev server
echo   URL: http://127.0.0.1:%PORT%/#/admin/login
echo   Keep the 8000 production server window running first.
echo   Keep this window open. Press Ctrl+C or close it to stop.
echo ============================================================
echo.

cd /d "%WEB%"
call pnpm exec vite --host 127.0.0.1 --port %PORT% --force

if errorlevel 1 (
  echo.
  echo [ERROR] Dev server failed to start or has stopped.
  pause
)
endlocal
