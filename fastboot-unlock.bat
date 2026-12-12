@echo off
setlocal
cd /d "%~dp0"
set "PATH=%~dp0runtime;%PATH%"
set "CUL=%~dp0payload\cul"

rem For devices whose unlock images are already flashed. No root, no writes.

fastboot devices 2>nul | find /i "fastboot" >nul && goto FB

adb get-state >nul 2>nul && (
  echo [*] device in system, rebooting to fastboot
  adb reboot bootloader
  timeout /t 12 /nobreak >nul
)
fastboot devices 2>nul | find /i "fastboot" >nul || (
  echo [!] No fastboot device.
  echo     Power off, then hold Volume Down + Power to enter fastboot.
  pause
  exit /b 1
)

:FB
fastboot getvar product 2>&1 | find /i "clover" >nul || echo [!] Not a clover device, check yourself

echo [*] stage token + unlock
fastboot stage "%CUL%\unlock.bin" || ( pause & exit /b 2 )
fastboot oem unlock || ( pause & exit /b 3 )
echo [DONE] Device reboots by itself. First boot wipes data, be patient.
pause
