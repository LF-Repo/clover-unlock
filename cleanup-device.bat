@echo off
chcp 65001 >nul
cd /d "%~dp0"

set "PATH=%~dp0runtime;%PATH%"
adb shell "su -c rm -rf /data/local/tmp/ar /data/local/tmp/cul /sdcard/cul_backup /data/local/tmp/cve2215_progress.log"
echo cleaned / 已清理
pause
