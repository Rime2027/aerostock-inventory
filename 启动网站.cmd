@echo off
setlocal
set "PORT=8000"
if not "%~1"=="" set "PORT=%~1"
title AeroStock - 127.0.0.1:%PORT%
set "ROOT=%~dp0"
set "PHP=%ROOT%_tools\php84\php.exe"
set "EXT=%ROOT%_tools\php84\ext"

if not exist "%PHP%" (
  echo [ERROR] PHP runtime not found: %PHP%
  pause
  exit /b 1
)

echo.
echo ============================================================
echo   AeroStock v1.0 - Production server
echo   URL: http://127.0.0.1:%PORT%/index.html#/admin/login
echo   Keep this window open. Press Ctrl+C or close it to stop.
echo ============================================================
echo.

cd /d "%ROOT%buildadmin"
"%PHP%" -n -d "extension_dir=%EXT%" -d extension=pdo_mysql -d extension=mysqli -d extension=gd -d extension=curl -d extension=mbstring -d extension=fileinfo -d extension=openssl -d extension=zip -d extension=exif -d extension=intl -d memory_limit=512M -S 127.0.0.1:%PORT% -t public public/router.php

if errorlevel 1 (
  echo.
  echo [ERROR] Server failed to start or has stopped.
  echo If the port is in use, the service may already be running.
  pause
)
endlocal
