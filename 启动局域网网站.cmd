@echo off
setlocal
set "PORT=8000"
if not "%~1"=="" set "PORT=%~1"
title AeroStock LAN - 0.0.0.0:%PORT%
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
echo   AeroStock v1.3 - LAN server (all network interfaces)
echo   Local URL: http://127.0.0.1:%PORT%/index.html#/admin/login
echo   LAN URL:   http://YOUR_LAN_IP:%PORT%/index.html#/admin/login
echo   Find YOUR_LAN_IP with: ipconfig  (WLAN IPv4 Address)
echo.
echo   Security: demo passwords. Use only on a trusted local network.
echo   Close the local-only 127.0.0.1 launcher before this one.
echo   Keep this window open; Ctrl+C or close it to stop.
echo ============================================================
echo.

cd /d "%ROOT%buildadmin"
"%PHP%" -n -d "extension_dir=%EXT%" -d extension=pdo_mysql -d extension=mysqli -d extension=gd -d extension=curl -d extension=mbstring -d extension=fileinfo -d extension=openssl -d extension=zip -d extension=exif -d extension=intl -d memory_limit=512M -S 0.0.0.0:%PORT% -t public public/router.php

if errorlevel 1 (
  echo.
  echo [ERROR] LAN server failed to start or has stopped.
  echo If the port is in use, close the existing 8000 server window first.
  pause
)
endlocal
