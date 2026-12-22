@echo off
rem Double-click me. Everything is done by files\install.ps1.
if not exist "%~dp0files\install.ps1" (
  echo Extract the whole zip first, then run install.bat from the extracted folder.
  pause
  exit /b 1
)
rem A PowerShell 7 parent leaks its module path into Windows PowerShell and breaks Expand-Archive.
set "PSModulePath="
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0files\install.ps1" %*
set RC=%ERRORLEVEL%
pause
exit /b %RC%
