@echo off
title PXE Boot Kit - Setup
cd /d "%~dp0"
echo.
if not exist "%~dp0Setup-PXE.ps1" (
  echo  Setup-PXE.ps1 was not found next to this file.
  echo.
  echo  You probably ran this from INSIDE the zip file.
  echo  Close this window, right-click the zip, choose "Extract All",
  echo  and run this file again from the extracted folder.
  echo.
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup-PXE.ps1"
echo.
pause
