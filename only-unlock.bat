@echo off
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

adb get-state >nul 2>nul || (
  echo [!] No device. Plug in USB and enable USB debugging.
  pause
  exit /b 1
)
adb wait-for-device

adb shell "su -c id" 2>nul | find "uid=0" >nul || (
  echo [!] No root. Run root-and-unlock.bat first.
  pause
  exit /b 1
)

echo [1/2] push + write partitions
adb shell mkdir -p /data/local/tmp/cul
adb push "%CUL%\xbl.elf" "%CUL%\abl.elf" "%CUL%\unlock.bin" /data/local/tmp/cul/ >nul 2>nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul 2>nul
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%LOG%" 2>&1
find "PAYLOAD_DONE" "%LOG%" >nul || (
  echo [!] payload failed, log: %LOG%
  type "%LOG%"
  pause
  exit /b 2
)
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul

echo [2/2] unlock
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || (
  echo [!] fastboot not connected or wrong device
  pause
  exit /b 3
)
fastboot stage "%CUL%\unlock.bin" || ( pause & exit /b 4 )
fastboot oem unlock || ( pause & exit /b 5 )
echo [DONE] Device reboots by itself. First boot wipes data, be patient.
pause
