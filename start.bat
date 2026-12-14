@echo off
cd /d "%~dp0"
echo.
echo   NovelReader
echo   -----------
echo   1. Desktop mode  (Tauri invoke)
echo   2. Browser mode  (HTTP server)
echo.
choice /c 12 /n /m "Choose [1/2]: "
if errorlevel 2 goto browser
if errorlevel 1 goto desktop

:desktop
call "%~dp0start-desktop.bat"
goto end

:browser
call "%~dp0start-browser.bat"
goto end

:end
