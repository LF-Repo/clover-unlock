@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

rem Kernel offsets (MIUI V10.3.2.0.ODJCNXM). For other ROMs re-calc from boot.img
rem 内核偏移，其它 ROM 需解包 boot.img 重算后替换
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
  echo [!] No device. Plug in USB and enable USB debugging / 未检测到设备：插好 USB、打开 USB 调试后重试
  pause & exit /b 1
)
adb wait-for-device
adb shell getprop ro.product.device | find /i "clover" >nul || echo [!] Not a clover device / 设备不是 clover，自行确认

echo [1/5] push / 推送文件
adb shell mkdir -p /data/local/tmp/ar /data/local/tmp/cul
adb push "%AR%\binout\adb_root" /data/local/tmp/ar/adb_root >nul 2>nul
adb push "%AR%\root.sh" /data/local/tmp/ar/root.sh >nul 2>nul
adb push "%AR%\supersu" /data/local/tmp/ar/supersu >nul 2>nul
adb push "%CUL%\xbl.elf" "%CUL%\abl.elf" "%CUL%\unlock.bin" /data/local/tmp/cul/ >nul 2>nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul 2>nul
adb shell chmod 755 /data/local/tmp/ar/adb_root /data/local/tmp/ar/root.sh

echo [2/5] exploit / 提权中
adb shell "cd /data/local/tmp/ar && ./adb_root auto %OFF_EP% %OFF_SEL% %OFF_MOD% /data/local/tmp/ar/root.sh"

echo [3/5] waiting for root / 等待 root（最长 90 秒）
set /a N=0
:W
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto R
set /a N+=1
if %N% GEQ 45 (
  echo [!] No root. Log tail: / 未拿到 root，日志尾部:
  adb shell tail -n 20 /data/local/tmp/cve2215_progress.log 2>nul
  echo     Reboot the tablet and retry / 重启平板后再试一次
  pause
  exit /b 2
)
timeout /t 2 /nobreak >nul
goto W

:R
echo [4/5] writing partitions / 写入分区（先自动备份）
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%LOG%" 2>&1
find "PAYLOAD_DONE" "%LOG%" >nul || ( echo [!] payload failed / payload 失败，日志: %LOG% & type "%LOG%" & pause & exit /b 3 )
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul

echo [5/5] unlock / 解锁
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || ( echo [!] fastboot not connected / fastboot 未连上或设备不对 & pause & exit /b 4 )
fastboot stage "%CUL%\unlock.bin" || ( pause & exit /b 5 )
fastboot oem unlock || ( pause & exit /b 6 )
echo [DONE] Unlocking, the device reboots by itself. First boot wipes data and takes a while / 完成。设备会自动重启，首次开机会清数据，时间较长
pause
