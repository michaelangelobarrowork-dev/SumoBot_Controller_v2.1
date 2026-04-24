@echo off
echo Patching flutter_bluetooth_serial for AGP 8.x...

set PLUGIN=%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\flutter_bluetooth_serial-0.4.0\android\build.gradle

if not exist "%PLUGIN%" (
    echo Plugin not found. Run "flutter pub get" first.
    pause
    exit /b 1
)

findstr /c:"namespace" "%PLUGIN%" >nul 2>&1
if %errorlevel%==0 (
    echo Already patched! No changes needed.
    pause
    exit /b 0
)

powershell -Command "(Get-Content '%PLUGIN%') -replace '(android\s*\{)', \"`$1`n    namespace \`\"io.github.edufolly.flutterbluetoothserial\`\"\" | Set-Content '%PLUGIN%'"

echo Patched! Now run: flutter run
pause
