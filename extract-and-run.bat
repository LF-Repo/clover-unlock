@echo off
chcp 65001 >nul
rem GitHub zip entry point - DOUBLE-CLICK THIS ONE
rem GitHub 下载包入口：只双击这一个文件
setlocal
cd /d "%~dp0"

echo.
echo =============================================================
echo   clover unlock
echo.
echo   Working directory / 工作目录: %CD%
echo.
echo   Scripts are now ready. Choose one:
echo   脚本已就绪，选择运行:
echo.
echo     1) root-and-unlock.bat  -  no root, full auto unlock / 无 root 全自动解锁
echo     2) only-unlock.bat      -  already rooted / 已 root 后解锁
echo     3) retry-root.bat       -  resume after partial exploit / 续跑
echo     4) fastboot-unlock.bat  -  images already flashed / 已刷入解锁文件
echo.
echo =============================================================
echo.
set /p CHOICE="Enter number / 输入数字 (1-4): "
if "%CHOICE%"=="1" goto S1
if "%CHOICE%"=="2" goto S2
if "%CHOICE%"=="3" goto S3
if "%CHOICE%"=="4" goto S4
echo invalid / 无效选择
pause & exit /b 1

:S1
call root-and-unlock.bat
goto END
:S2
call only-unlock.bat
goto END
:S3
call retry-root.bat
goto END
:S4
call fastboot-unlock.bat
goto END

:END
pause
