@echo off
setlocal EnableExtensions

rem Merge the two PeakLLM Developer IPA release parts on Windows.
rem Usage: double-click, or run from cmd in the folder containing the parts.

set "SCRIPT_DIR=%~dp0"
set "WORK_DIR="
if exist "PeakLLM-developer.ipa.part1" if exist "PeakLLM-developer.ipa.part2" set "WORK_DIR=%CD%"
if not defined WORK_DIR if exist "%SCRIPT_DIR%PeakLLM-developer.ipa.part1" if exist "%SCRIPT_DIR%PeakLLM-developer.ipa.part2" set "WORK_DIR=%SCRIPT_DIR%"
if not defined WORK_DIR (
  echo Error: prerequisite parts not found.
  echo Expected PeakLLM-developer.ipa.part1 and PeakLLM-developer.ipa.part2 in the current folder or beside this script.
  pause
  exit /b 1
)
cd /d "%WORK_DIR%"

set "EXPECT1=a909afa2477f1635d2d351c477ad4e0feca7a69d3b8528760c2516091598078b"
set "EXPECT2=1a11efd3ef191024d8e41959e7d068836905ac7fda1ed1d4d4bffb0e26d7b9ce"

where powershell >nul 2>&1
if not errorlevel 1 (
  echo Verifying SHA-256 checksums...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $h1=(Get-FileHash -Algorithm SHA256 -LiteralPath 'PeakLLM-developer.ipa.part1').Hash.ToLower(); if($h1 -ne '%EXPECT1%'){Write-Host ('Error: SHA-256 mismatch for part1. expected %EXPECT1%, actual ' + $h1); exit 1}; $h2=(Get-FileHash -Algorithm SHA256 -LiteralPath 'PeakLLM-developer.ipa.part2').Hash.ToLower(); if($h2 -ne '%EXPECT2%'){Write-Host ('Error: SHA-256 mismatch for part2. expected %EXPECT2%, actual ' + $h2); exit 1}; Write-Host 'SHA-256 verification passed for part1 and part2.'"
  if errorlevel 1 (
    echo Re-download the parts from the v1.1.0 Release and try again.
    pause
    exit /b 1
  )
) else (
  echo Warning: PowerShell not found; skipping SHA-256 verification.
)

echo Merging parts -^> PeakLLM-developer.ipa ...
copy /b "PeakLLM-developer.ipa.part1" + "PeakLLM-developer.ipa.part2" "PeakLLM-developer.ipa" >nul
if errorlevel 1 (
  echo Error: copy failed.
  pause
  exit /b 1
)

if exist "PeakLLM-developer.ipa" (
  echo Done: %WORK_DIR%PeakLLM-developer.ipa
) else (
  echo Error: output file was not created.
  pause
  exit /b 1
)
endlocal
exit /b 0
