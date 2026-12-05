@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

set "PATH=%~dp0runtime;%PATH%"
set "CUL=%~dp0payload\cul"
set "LOGDIR=%~dp0logs"
if not exist "%LOGDIR%" mkdir "%LOGDIR%"
set "TS=%date:/=-%"
set "TS=%TS::=-%"
set "TS=%TS: =_%"
set "LOG=%LOGDIR%\%TS%.log"

adb wait-for-device

adb shell "su -c id" 2>nul | find "uid=0" >nul || (
  echo [!] 没有 root，先跑 root_and_unlock.bat 或 app 提权
  pause & exit /b 1
)

echo [1/3] push + 写入分区
adb shell mkdir -p /data/local/tmp/cul
adb push "%CUL%\xbl.elf" "%CUL%\abl.elf" "%CUL%\unlock.bin" /data/local/tmp/cul/ >nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%LOG%" 2>&1
find "PAYLOAD_DONE" "%LOG%" >nul || ( echo [!] payload 失败，日志 %LOG% & type "%LOG%" & pause & exit /b 2 )
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul

echo [2/3] 解锁
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || ( echo [!] fastboot 未连上或设备不对 & pause & exit /b 3 )
fastboot stage "%CUL%\unlock.bin" || ( pause & exit /b 4 )
fastboot oem unlock || ( pause & exit /b 5 )
fastboot reboot
echo [完成] 首次开机会清数据，时间较长
pause
