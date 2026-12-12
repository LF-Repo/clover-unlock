@echo off
setlocal
cd /d "%~dp0"

rem Kernel offsets, MIUI V10.3.2.0.ODJCNXM. Other ROMs need recalc from boot.img
set OFF_EP=0x1a79dc
set OFF_SEL=0x2450e7c
set OFF_MOD=0x219f390

set "PATH=%~dp0runtime;%PATH%"
set "CUL=%~dp0payload\cul"
set "AR=%~dp0adb_root"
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
adb shell getprop ro.product.device | find /i "clover" >nul || echo [!] Not a clover device, check yourself

echo [1/5] push files
adb shell mkdir -p /data/local/tmp/ar /data/local/tmp/cul
adb push "%AR%\binout\adb_root" /data/local/tmp/ar/adb_root >nul 2>nul
adb push "%AR%\root.sh" /data/local/tmp/ar/root.sh >nul 2>nul
adb push "%AR%\supersu" /data/local/tmp/ar/supersu >nul 2>nul
adb push "%CUL%\xbl.elf" "%CUL%\abl.elf" "%CUL%\unlock.bin" /data/local/tmp/cul/ >nul 2>nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul 2>nul
adb shell chmod 755 /data/local/tmp/ar/adb_root /data/local/tmp/ar/root.sh

echo [2/5] run exploit
adb shell "cd /data/local/tmp/ar && ./adb_root auto %OFF_EP% %OFF_SEL% %OFF_MOD% /data/local/tmp/ar/root.sh"

echo [3/5] wait for root, up to 90s
set /a N=0
:W
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto R
set /a N+=1
if %N% GEQ 45 (
  echo [!] No root. Last log lines:
  adb shell tail -n 20 /data/local/tmp/cve2215_progress.log 2>nul
  echo     Reboot the tablet and run this script again.
  pause
  exit /b 2
)
timeout /t 2 /nobreak >nul
goto W

:R
echo [4/5] write partitions, originals are backed up first
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%LOG%" 2>&1
find "PAYLOAD_DONE" "%LOG%" >nul || (
  echo [!] payload failed, log: %LOG%
  type "%LOG%"
  pause
  exit /b 3
)
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul

echo [5/5] unlock
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || (
  echo [!] fastboot not connected or wrong device
  pause
  exit /b 4
)
fastboot stage "%CUL%\unlock.bin" || ( pause & exit /b 5 )
fastboot oem unlock || ( pause & exit /b 6 )
echo [DONE] Device reboots by itself. First boot wipes data, be patient.
pause
