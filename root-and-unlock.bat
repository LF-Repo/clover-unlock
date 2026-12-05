@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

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

adb wait-for-device
adb shell getprop ro.product.device | find /i "clover" >nul || echo [!] 设备不是 clover，继续前自行确认

echo [1/5] push
adb shell mkdir -p /data/local/tmp/ar /data/local/tmp/cul
adb push "%AR%\binout\adb_root" /data/local/tmp/ar/adb_root >nul
adb push "%AR%\root.sh" /data/local/tmp/ar/root.sh >nul
adb push "%AR%\supersu" /data/local/tmp/ar/supersu >nul
adb push "%CUL%\xbl.elf" "%CUL%\abl.elf" "%CUL%\unlock.bin" /data/local/tmp/cul/ >nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul
adb shell chmod 755 /data/local/tmp/ar/adb_root /data/local/tmp/ar/root.sh

echo [2/5] exploit
adb shell "cd /data/local/tmp/ar && ./adb_root auto %OFF_EP% %OFF_SEL% %OFF_MOD% /data/local/tmp/ar/root.sh"

echo [3/5] 等待 root
set /a N=0
:W
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto R
set /a N+=1
if %N% GEQ 45 (
  echo [!] 未拿到 root，日志:
  adb shell tail -n 20 /data/local/tmp/cve2215_progress.log 2>nul
  echo 重启平板后再试一次；仍失败则改用 app 提权后跑 unlock_one_click.bat
  pause
  exit /b 2
)
timeout /t 2 /nobreak >nul
goto W

:R
echo [4/5] 写入分区
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%LOG%" 2>&1
find "PAYLOAD_DONE" "%LOG%" >nul || ( echo [!] payload 失败，日志 %LOG% & type "%LOG%" & pause & exit /b 3 )
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul

echo [5/5] 解锁
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || ( echo [!] fastboot 未连上或设备不对 & pause & exit /b 4 )
fastboot stage "%CUL%\unlock.bin" || ( pause & exit /b 5 )
fastboot oem unlock || ( pause & exit /b 6 )
fastboot reboot
echo [完成] 首次开机会清数据，时间较长
pause
