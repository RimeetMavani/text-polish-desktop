@echo off
title AI Rewriter installer build
cd /d "E:\workspace\App shortcur english"
set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"
set "LOG=installer-%RANDOM%.log"
taskkill /F /IM ai-rewriter.exe >/dev/null 2>&1
del /q installer-*.log >/dev/null 2>&1
echo ===== INSTALLER BUILD START ===== > %LOG%
echo This takes 10-20 minutes. Leave this window open. >> %LOG%
call npm install >> %LOG% 2>&1
call npm run tauri build >> %LOG% 2>&1
echo [%date% %time%] build exited with code %errorlevel% >> %LOG%
echo ===== OUTPUT FILES ===== >> %LOG%
dir /s /b "src-tauri\target\release\bundle" >> %LOG% 2>&1
echo DONE >> %LOG%
pause
