@echo off
setlocal
cd /d "%~dp0"

echo.
echo ============================================================
echo   clover unlock  -  Xiaomi Pad 4 / 4 Plus
echo.
echo   Folder: %CD%
echo.
echo   1) root-and-unlock.bat   not rooted, full auto
echo   2) only-unlock.bat       already rooted
echo   3) retry-root.bat        resume after partial run
echo   4) fastboot-unlock.bat   unlock images already flashed
echo   5) cleanup-device.bat    remove temp files on device
echo ============================================================
echo.

set "CHOICE="
set /p CHOICE="Run which script? [1-5]: "

if "%CHOICE%"=="1" goto A
if "%CHOICE%"=="2" goto B
if "%CHOICE%"=="3" goto C
if "%CHOICE%"=="4" goto D
if "%CHOICE%"=="5" goto E

echo Bad choice: %CHOICE%
pause
exit /b 1

:A
call root-and-unlock.bat
goto end

:B
call only-unlock.bat
goto end

:C
call retry-root.bat
goto end

:D
call fastboot-unlock.bat
goto end

:E
call cleanup-device.bat
goto end

:end
pause
