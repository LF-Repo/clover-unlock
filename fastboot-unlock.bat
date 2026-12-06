@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set "PATH=%~dp0runtime;%PATH%"
set "CUL=%~dp0payload\cul"

rem For devices whose unlock images are already flashed. No root, no writes.
rem 适用: 已刷入解锁文件(补丁版 xbl/abl)，只差 fastboot 里执行解锁。免 root，不写分区。

fastboot devices 2>nul | find /i "fastboot" >nul && goto FB

adb get-state >nul 2>nul && (
  echo [*] device in system, rebooting to fastboot / 设备在系统内，重启进 fastboot
  adb reboot bootloader
  timeout /t 12 /nobreak >nul
)
fastboot devices 2>nul | find /i "fastboot" >nul || (
  echo [!] No fastboot device / 未检测到 fastboot 设备
  echo     Power off, then hold Volume Down + Power / 关机后按住 音量下 + 电源 键进 fastboot，再跑本脚本
  pause & exit /b 1
)

:FB
fastboot getvar product 2>&1 | find /i "clover" >nul || echo [!] Not a clover device / 设备不是 clover，自行确认

echo [*] stage token + unlock / 推送令牌并解锁
fastboot stage "%CUL%\unlock.bin" || ( pause & exit /b 2 )
fastboot oem unlock || ( pause & exit /b 3 )
fastboot getvar unlocked 2>&1 | find /i "yes" >nul && echo [OK] unlocked / 已解锁
echo [DONE] Unlocking, the device reboots by itself. First boot wipes data and takes a while / 完成。设备会自动重启，首次开机会清数据，时间较长
pause
