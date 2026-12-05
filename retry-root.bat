@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set "PATH=%~dp0runtime;%PATH%"
if not exist logs mkdir logs

adb get-state >nul 2>nul || ( echo [!] 没检测到设备 & pause & exit /b 1 )

echo [*] 检查现有 root
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto PAYLOAD

echo [*] modprobe_path 检查
adb shell cat /proc/sys/kernel/modprobe 2>nul | find "root.sh" >nul || (
  echo [!] modprobe_path 未指向 root.sh，本周期 exploit 不可用
  echo     重启平板后跑 root_and_unlock.bat
  pause & exit /b 1
)

echo [*] 推送 root.sh + 重新触发
adb push "%~dp0adb_root\root.sh" /data/local/tmp/ar/root.sh >nul
adb push "%~dp0adb_root\retrigger.sh" /data/local/tmp/ar/retrigger.sh >nul
adb shell chmod 755 /data/local/tmp/ar/root.sh /data/local/tmp/ar/retrigger.sh
adb shell sh /data/local/tmp/ar/retrigger.sh

echo [*] 等待结果（最长 5 分钟）
set /a N=0
:W
adb shell "su -c id" 2>nul | find "uid=0" >nul && goto PAYLOAD
adb shell "grep -q PAYLOAD_DONE /data/local/tmp/ar/root_sh.log" 2>nul && goto UNLOCK
set /a N+=1
if %N% GEQ 150 (
  echo [!] 超时。root_sh.log 状态:
  adb shell ls -l /data/local/tmp/ar/root_sh.log
  adb shell tail -n 40 /data/local/tmp/ar/root_sh.log
  pause & exit /b 2
)
timeout /t 2 /nobreak >nul
goto W

:PAYLOAD
echo [OK] root 可用，写入分区
adb shell mkdir -p /data/local/tmp/cul
adb push "%~dp0payload\cul\xbl.elf" "%~dp0payload\cul\abl.elf" "%~dp0payload\cul\unlock.bin" /data/local/tmp/cul/ >nul
adb push "%~dp0payload\unlock_payload.sh" /data/local/tmp/cul/unlock_payload.sh >nul
adb shell "su -c sh /data/local/tmp/cul/unlock_payload.sh" > "%~dp0logs\payload.log" 2>&1
find "PAYLOAD_DONE" "%~dp0logs\payload.log" >nul || (
  echo [!] payload 失败:
  type "%~dp0logs\payload.log"
  pause & exit /b 3
)
echo [OK] 分区写入完成并校验

:UNLOCK
set "TS=%date:/=-%"
set "TS=%TS::=-%"
set "TS=%TS: =_%"
adb pull /sdcard/cul_backup "%~dp0backup_%TS%" >nul 2>nul
echo [*] 解锁
adb reboot bootloader
timeout /t 10 /nobreak >nul
fastboot getvar product 2>&1 | find /i "clover" >nul || ( echo [!] fastboot 未连上或设备不对 & pause & exit /b 4 )
fastboot stage "%~dp0payload\cul\unlock.bin" || ( pause & exit /b 5 )
fastboot oem unlock || ( pause & exit /b 6 )
fastboot reboot
echo [完成] 首次开机会清数据，时间较长
pause
