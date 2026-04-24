@echo off
REM =============================================================
REM Sumobot Controller – Setup & Build Script (Windows)
REM Double-click or run from inside the sumobot_controller\ folder
REM =============================================================
setlocal EnableDelayedExpansion
title Sumobot Controller – Build

echo.
echo ================================================
echo   SUMOBOT CONTROLLER - Setup ^& Build (Windows)
echo ================================================
echo.

REM ── 1. Check Flutter ─────────────────────────────────────────────────────
where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [FAIL] Flutter not found.
    echo Install from: https://docs.flutter.dev/get-started/install
    pause & exit /b 1
)
for /f "tokens=*" %%v in ('flutter --version 2^>nul ^| findstr /i "Flutter"') do echo [ OK ] %%v

REM ── 2. Check local.properties ────────────────────────────────────────────
if not exist "android\local.properties" (
    echo [WARN] android\local.properties not found. Copying template...
    copy "android\local.properties.template" "android\local.properties"

    REM Try auto-detect Flutter SDK
    for /f "delims=" %%p in ('where flutter') do set FLUTTER_EXE=%%p
    set FLUTTER_SDK=!FLUTTER_EXE:\bin\flutter.bat=!

    REM Try common Android SDK location
    if defined ANDROID_HOME (
        set ANDROID_SDK=!ANDROID_HOME!
    ) else (
        set ANDROID_SDK=%LOCALAPPDATA%\Android\Sdk
    )

    REM Write paths using PowerShell
    powershell -Command ^
        "(Get-Content 'android\local.properties') ^
        -replace '/path/to/flutter', '!FLUTTER_SDK:\=\\!' ^
        -replace '/path/to/android/sdk', '!ANDROID_SDK:\=\\!' ^
        | Set-Content 'android\local.properties'"

    echo [ OK ] Created android\local.properties
    echo [INFO] flutter.sdk = !FLUTTER_SDK!
    echo [INFO] sdk.dir     = !ANDROID_SDK!
    echo [WARN] Edit android\local.properties if paths are wrong.
)

REM ── 3. gradle-wrapper.jar ────────────────────────────────────────────────
for %%F in ("android\gradle\wrapper\gradle-wrapper.jar") do set JAR_SIZE=%%~zF
if !JAR_SIZE! LSS 50000 (
    echo [INFO] Fetching gradle-wrapper.jar from Flutter SDK...
    for /f "tokens=2 delims==" %%s in ('findstr "flutter.sdk" android\local.properties') do set FSDK=%%s
    set FSDK=!FSDK: =!
    if exist "!FSDK!\packages\flutter_tools\gradle\gradle-wrapper.jar" (
        copy "!FSDK!\packages\flutter_tools\gradle\gradle-wrapper.jar" ^
             "android\gradle\wrapper\gradle-wrapper.jar" >nul
        echo [ OK ] Copied gradle-wrapper.jar from Flutter SDK
    ) else (
        echo [WARN] Could not locate gradle-wrapper.jar - Flutter will handle on first run.
    )
)

REM ── 4. Flutter pub get ───────────────────────────────────────────────────
echo [INFO] Installing dependencies...
flutter pub get
if %ERRORLEVEL% NEQ 0 ( echo [FAIL] pub get failed & pause & exit /b 1 )
echo [ OK ] Dependencies installed

REM ── 5. App icon ──────────────────────────────────────────────────────────
for %%F in ("assets\images\gamepad.png") do set ICON_SIZE=%%~zF
if !ICON_SIZE! GTR 10000 (
    echo [INFO] Generating launcher icons...
    dart run flutter_launcher_icons
    if %ERRORLEVEL% EQU 0 ( echo [ OK ] Icons generated )
) else (
    echo [WARN] Placeholder icon detected. Replace assets\images\gamepad.png with
    echo [WARN] your 1024x1024 PNG, then re-run to generate proper icons.
)

REM ── 6. Build APK ─────────────────────────────────────────────────────────
echo [INFO] Building release APK (this takes 2-5 minutes first time)...
flutter build apk --release --no-shrink
if %ERRORLEVEL% NEQ 0 ( echo [FAIL] Build failed & pause & exit /b 1 )

echo.
echo ================================================
echo  [ OK ] Build complete!
echo.
echo  APK: build\app\outputs\flutter-apk\app-release.apk
echo.
echo  Install: adb install build\app\outputs\flutter-apk\app-release.apk
echo ================================================
echo.
pause
