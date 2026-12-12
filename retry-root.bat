@echo off
setlocal
cd /d "%~dp0"
set "PATH=%~dp0runtime;%PATH%"
if not exist logs mkdir logs

adb get-state >nul 2>nul || (
  echo [!] No device. Plug in USB and enable USB debugging.
  pause
  exit /b 1
)

echo [*] checking existing root
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto PAYLOAD

echo [*] checking kernel exploit state
adb shell cat /proc/sys/kernel/modprobe 2>nul | find "root.sh" >nul || (
  echo [!] Exploit state gone. Reboot tablet and run root-and-unlock.bat
  pause
  exit /b 1
)

echo [*] push root.sh + retrigger
adb push "%~dp0adb_root\root.sh" /data/local/tmp/ar/root.sh >nul 2>nul
adb push "%~dp0adb_root\retrigger.sh" /data/local/tmp/ar/retrigger.sh >nul 2>nul
adb shell chmod 755 /data/local/tmp/ar/root.sh /data/local/tmp/ar/retrigger.sh
adb shell sh /data/local/tmp/ar/retrigger.sh

echo [*] waiting, up to 5 min
set /a N=0
:W
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto PAYLOAD
adb shell "grep -q PAYLOAD_DONE /data/local/tmp/ar/root_sh.log" 2>nul && goto UNLOCK
set /a N+=1
if %N% GEQ 150 (
  echo [!] Timeout. Last log lines:
  adb shell tail -n 40 /data/local/tmp/ar/root_sh.log 2>nul
  pause
  exit /b 2
)
timeout /t 2 /nobreak >nul
goto W

:PAYLOAD
echo [OK] root ready, writing partitions
adb shell mkdir -p /data/local/tmp/cul
adb push "%~dp0payload\cul\xbl.elf" "%~dp0payload\cul\abl.elf" "%~dp0payload\cul\unlock.bin" /data/local/tmp/cul/ >nul 2>nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul 2>nul
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%~dp0logs\payload.log" 2>&1
find "PAYLOAD_DONE" "%~dp0logs\payload.log" >nul || (
  echo [!] payload failed:
  type "%~dp0logs\payload.log"
  pause
  exit /b 3
)
echo [OK] partitions written and verified

:UNLOCK
set "TS=%date:/=-%"
set "TS=%TS::=-%"
set "TS=%TS: =_%"
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul
echo [*] unlock
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || (
  echo [!] fastboot not connected or wrong device
  pause
  exit /b 4
)
fastboot stage "%~dp0payload\cul\unlock.bin" || ( pause & exit /b 5 )
fastboot oem unlock || ( pause & exit /b 6 )
echo [DONE] Device reboots by itself. First boot wipes data, be patient.
pause
