@echo off
chcp 65001 >nul
rem GitHub zip launcher - tell user to extract first
rem GitHub 下载包引导：先解压再运行
echo.
echo  =============================================================
echo   clover unlock
echo.
echo   WARNING: DOUBLE-CLICKING .bat FROM INSIDE A ZIP WILL CRASH.
echo   警告: 不要在压缩包内直接双击运行脚本。
echo.
echo   1. Right-click this .zip -> Extract all / 右键解压全部
echo   2. Open the extracted folder, run root-and-unlock.bat
echo      进入解压后的文件夹，双击 root-and-unlock.bat
echo.
echo =============================================================
echo.
pause
explorer .
