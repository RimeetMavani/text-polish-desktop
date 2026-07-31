@echo off
title AI Rewriter
cd /d "E:\workspace\App shortcur english"
set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"
set "LOG=build-%RANDOM%.log"
taskkill /F /IM ai-rewriter.exe >/dev/null 2>&1
del /q build-*.log >/dev/null 2>&1
echo ===== AI REWRITER DEV RUN ===== > %LOG%
where cargo >> %LOG% 2>&1
if not errorlevel 1 goto haverust
echo cargo not found - installing Rust via winget... >> %LOG%
winget install --id Rustlang.Rustup -e --silent --accept-source-agreements --accept-package-agreements >> %LOG% 2>&1
where cargo >> %LOG% 2>&1
if errorlevel 1 (
  echo CARGO_STILL_NOT_FOUND >> %LOG%
  goto end
)
:haverust
call npm install >> %LOG% 2>&1
echo [%date% %time%] starting tauri dev... >> %LOG%
call npm run tauri dev >> %LOG% 2>&1
echo [%date% %time%] tauri dev exited with code %errorlevel% >> %LOG%
:end
pause
