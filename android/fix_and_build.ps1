# ============================================================
# fix_and_build.ps1
# Run this ONCE from your project folder in PowerShell:
#   .\fix_and_build.ps1
# ============================================================

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  SumoBot - Fix bluetooth plugin & build APK" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# ── Step 1: Find the plugin build.gradle ────────────────────────────────────
$pubCache = "$env:LOCALAPPDATA\Pub\Cache"
$pluginBuildFile = "$pubCache\hosted\pub.dev\flutter_bluetooth_serial-0.4.0\android\build.gradle"

if (-not (Test-Path $pluginBuildFile)) {
    Write-Host "[INFO] Plugin not in cache yet. Running flutter pub get..." -ForegroundColor Yellow
    flutter pub get
    Start-Sleep -Seconds 2
}

if (-not (Test-Path $pluginBuildFile)) {
    Write-Host "[ERROR] Cannot find plugin at:" -ForegroundColor Red
    Write-Host "  $pluginBuildFile" -ForegroundColor Red
    Write-Host "Please run 'flutter pub get' manually first." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "[OK] Found plugin at:" -ForegroundColor Green
Write-Host "  $pluginBuildFile"
Write-Host ""

# ── Step 2: Read and patch the file ─────────────────────────────────────────
$content = Get-Content $pluginBuildFile -Raw

$patched = $false

# Patch 1: Force compileSdkVersion to 33
if ($content -match "compileSdkVersion\s+\d+") {
    $newContent = $content -replace "compileSdkVersion\s+\d+", "compileSdkVersion 33"
    if ($newContent -ne $content) {
        $content = $newContent
        Write-Host "[PATCH] Set compileSdkVersion = 33" -ForegroundColor Green
        $patched = $true
    }
} else {
    Write-Host "[WARN] compileSdkVersion line not found - may already be patched" -ForegroundColor Yellow
}

# Patch 2: Add namespace if missing (needed for AGP 8.x)
if ($content -notmatch "namespace") {
    $content = $content -replace "(android\s*\{)", "`$1`n    namespace `"io.github.edufolly.flutterbluetoothserial`""
    Write-Host "[PATCH] Added namespace" -ForegroundColor Green
    $patched = $true
}

if ($patched) {
    Set-Content -Path $pluginBuildFile -Value $content -Encoding UTF8 -NoNewline
    Write-Host "[OK] Plugin build.gradle patched successfully" -ForegroundColor Green
} else {
    Write-Host "[OK] Plugin already patched, no changes needed" -ForegroundColor Green
}

Write-Host ""

# ── Step 3: Clear Gradle cache for this plugin only ─────────────────────────
Write-Host "[INFO] Clearing Gradle build cache for flutter_bluetooth_serial..." -ForegroundColor Yellow

$gradleCachePaths = @(
    "$env:USERPROFILE\.gradle\caches",
    "$env:LOCALAPPDATA\Gradle\caches"
)

foreach ($cachePath in $gradleCachePaths) {
    if (Test-Path $cachePath) {
        Get-ChildItem -Path $cachePath -Recurse -Filter "*bluetooth_serial*" -ErrorAction SilentlyContinue |
            Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# Also clear Flutter's build output for the plugin
$flutterBuildPlugin = "build\flutter_bluetooth_serial"
if (Test-Path $flutterBuildPlugin) {
    Remove-Item $flutterBuildPlugin -Recurse -Force
    Write-Host "[OK] Cleared Flutter build cache for plugin" -ForegroundColor Green
}

Write-Host ""

# ── Step 4: Run flutter clean ────────────────────────────────────────────────
Write-Host "[INFO] Running flutter clean..." -ForegroundColor Yellow
flutter clean
Write-Host ""

# ── Step 5: Build release APK ────────────────────────────────────────────────
Write-Host "[INFO] Building release APK..." -ForegroundColor Yellow
Write-Host ""
flutter build apk --release

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "================================================" -ForegroundColor Green
    Write-Host "  SUCCESS! APK built." -ForegroundColor Green
    Write-Host "  Location: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Green
    Write-Host "================================================" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "================================================" -ForegroundColor Red
    Write-Host "  Build failed. See error above." -ForegroundColor Red
    Write-Host "================================================" -ForegroundColor Red
}

Write-Host ""
Read-Host "Press Enter to exit"
