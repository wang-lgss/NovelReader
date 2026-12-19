@echo off
cd /d "%~dp0"

echo ========================================
echo   NovelReader - Build ^& Package
echo ========================================
echo.

REM Get version from tauri.conf.json
for /f "tokens=*" %%i in ('powershell -Command "(Get-Content src-tauri\tauri.conf.json | ConvertFrom-Json).version"') do set VERSION=%%i
echo Version: %VERSION%
echo.

REM Step 1: Build server binary
echo [1/5] Building server...
cargo build --release --manifest-path src-tauri\Cargo.toml --bin server
if errorlevel 1 (
    echo Server build failed!
    pause
    exit /b 1
)
echo.

REM Step 2: Stage frontend resources for browser mode and installer
echo [2/5] Staging frontend resources...
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; if (Test-Path 'src-tauri\resources\frontend') { Remove-Item 'src-tauri\resources\frontend' -Recurse -Force }; Copy-Item 'frontend' 'src-tauri\resources\frontend' -Recurse"
if errorlevel 1 (
    echo Staging frontend resources failed!
    pause
    exit /b 1
)
echo.

REM Step 3: Tauri build
echo [3/5] Building Tauri app...
call npx tauri build
if errorlevel 1 (
    echo Build failed!
    pause
    exit /b 1
)
echo.

REM Step 4: Create portable zip
echo [4/5] Creating portable zip...
set RELEASE_DIR=src-tauri\target\release
set DIST_DIR=dist
if exist "%DIST_DIR%" rmdir /s /q "%DIST_DIR%"
mkdir "%DIST_DIR%"

copy /Y "%RELEASE_DIR%\NovelReader.exe" "%DIST_DIR%\NovelReader.exe" >nul
if errorlevel 1 (
    echo Missing NovelReader.exe!
    pause
    exit /b 1
)
copy /Y "%RELEASE_DIR%\server.exe" "%DIST_DIR%\server.exe" >nul
if errorlevel 1 (
    echo Missing server.exe!
    pause
    exit /b 1
)
mkdir "%DIST_DIR%\resources"
xcopy "src-tauri\resources\heif" "%DIST_DIR%\resources\heif" /E /I /Y >nul
if errorlevel 1 (
    echo Copying heif resources failed!
    pause
    exit /b 1
)
xcopy "src-tauri\resources\frontend" "%DIST_DIR%\resources\frontend" /E /I /Y >nul
if errorlevel 1 (
    echo Copying frontend resources failed!
    pause
    exit /b 1
)

set PORTABLE=NovelReader_%VERSION%_x64-portable.zip
powershell -NoProfile -Command "Compress-Archive -Path '%DIST_DIR%\NovelReader.exe','%DIST_DIR%\server.exe','%DIST_DIR%\resources' -DestinationPath '%DIST_DIR%\%PORTABLE%' -Force"
if errorlevel 1 (
    echo Creating portable zip failed!
    pause
    exit /b 1
)
echo %PORTABLE% created.
echo.

REM Step 5: Copy NSIS installer
echo [5/5] Copying installer...
set BUNDLE_NSIS=src-tauri\target\release\bundle\nsis
set SETUP=NovelReader_%VERSION%_x64-setup.exe
if exist "%BUNDLE_NSIS%\%SETUP%" (
    copy /Y "%BUNDLE_NSIS%\%SETUP%" "%DIST_DIR%\" >nul
    echo %SETUP% copied.
) else (
    echo Warning: %SETUP% not found, skipping.
)
echo.

echo ========================================
echo   Done! Output in dist/:
echo     - %PORTABLE%
echo     - %SETUP%
echo ========================================
pause
