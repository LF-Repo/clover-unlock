@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set "PATH=%~dp0runtime;%PATH%"
if not exist logs mkdir logs

adb get-state >nul 2>nul || (
  echo [!] No device. Plug in USB and enable USB debugging / 未检测到设备：插好 USB、打开 USB 调试后重试
  pause & exit /b 1
)

echo [*] checking existing root / 检查现有 root
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto PAYLOAD

echo [*] checking modprobe_path / 检查内核 exploit 状态
adb shell cat /proc/sys/kernel/modprobe 2>nul | find "root.sh" >nul || (
  echo [!] Exploit state is gone. Reboot the tablet and run root-and-unlock.bat / 本开机周期 exploit 不可用，重启平板后跑 root-and-unlock.bat
  pause & exit /b 1
)

echo [*] push root.sh + retrigger / 推送脚本并重新触发
adb push "%~dp0adb_root\root.sh" /data/local/tmp/ar/root.sh >nul 2>nul
adb push "%~dp0adb_root\retrigger.sh" /data/local/tmp/ar/retrigger.sh >nul 2>nul
adb shell chmod 755 /data/local/tmp/ar/root.sh /data/local/tmp/ar/retrigger.sh
adb shell sh /data/local/tmp/ar/retrigger.sh

echo [*] waiting / 等待结果（最长 5 分钟）
set /a N=0
:W
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto PAYLOAD
adb shell "grep -q PAYLOAD_DONE /data/local/tmp/ar/root_sh.log" 2>nul && goto UNLOCK
set /a N+=1
if %N% GEQ 150 (
  echo [!] Timeout. Log tail: / 超时，日志尾部:
  adb shell tail -n 40 /data/local/tmp/ar/root_sh.log 2>nul
  pause & exit /b 2
)
timeout /t 2 /nobreak >nul
goto W

:PAYLOAD
echo [OK] root ready, writing partitions / root 可用，写入分区
adb shell mkdir -p /data/local/tmp/cul
adb push "%~dp0payload\cul\xbl.elf" "%~dp0payload\cul\abl.elf" "%~dp0payload\cul\unlock.bin" /data/local/tmp/cul/ >nul 2>nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul 2>nul
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%~dp0logs\payload.log" 2>&1
find "PAYLOAD_DONE" "%~dp0logs\payload.log" >nul || (
  echo [!] payload failed / payload 失败:
  type "%~dp0logs\payload.log"
  pause & exit /b 3
)
echo [OK] partitions written and verified / 分区写入完成并校验

:UNLOCK
set "TS=%date:/=-%"
set "TS=%TS::=-%"
set "TS=%TS: =_%"
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul
echo [*] unlock / 解锁
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || ( echo [!] fastboot not connected / fastboot 未连上或设备不对 & pause & exit /b 4 )
fastboot stage "%~dp0payload\cul\unlock.bin" || ( pause & exit /b 5 )
fastboot oem unlock || ( pause & exit /b 6 )
echo [DONE] Unlocking, the device reboots by itself. First boot wipes data and takes a while / 完成。设备会自动重启，首次开机会清数据，时间较长
pause
