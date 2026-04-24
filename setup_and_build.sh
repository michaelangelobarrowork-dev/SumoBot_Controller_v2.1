#!/bin/bash
# =============================================================
# Sumobot Controller – One-shot Setup & Build Script (macOS / Linux)
# Run from inside the sumobot_controller/ folder:
#   chmod +x setup_and_build.sh && ./setup_and_build.sh
# =============================================================
set -e
CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'

log()  { echo -e "${CYAN}[INFO]${NC} $*"; }
ok()   { echo -e "${GREEN}[ OK ]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
fail() { echo -e "${RED}[FAIL]${NC} $*"; exit 1; }

echo ""
echo -e "${CYAN}================================================${NC}"
echo -e "${CYAN}   SUMOBOT CONTROLLER – Setup & Build Script   ${NC}"
echo -e "${CYAN}================================================${NC}"
echo ""

# ── 1. Check Flutter ──────────────────────────────────────────────────────────
command -v flutter &>/dev/null || fail "Flutter not found. Install: https://docs.flutter.dev/get-started/install"
FLUTTER_VER=$(flutter --version 2>/dev/null | head -1)
ok "Flutter found: $FLUTTER_VER"

# ── 2. Check local.properties ─────────────────────────────────────────────────
if [ ! -f "android/local.properties" ]; then
  warn "android/local.properties not found. Creating from template..."
  cp android/local.properties.template android/local.properties

  # Try to auto-detect Flutter SDK path
  FLUTTER_SDK=$(which flutter | sed 's|/bin/flutter||')
  ANDROID_SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"

  sed -i.bak "s|/path/to/flutter|$FLUTTER_SDK|g" android/local.properties
  sed -i.bak "s|/path/to/android/sdk|$ANDROID_SDK|g" android/local.properties
  rm -f android/local.properties.bak
  ok "Created android/local.properties (auto-detected paths)"
  log "  flutter.sdk = $FLUTTER_SDK"
  log "  sdk.dir     = $ANDROID_SDK"
  warn "If the build fails, edit android/local.properties with correct paths."
fi

# ── 3. Fetch gradle-wrapper.jar if stub ──────────────────────────────────────
WRAPPER_JAR="android/gradle/wrapper/gradle-wrapper.jar"
WRAPPER_SIZE=$(wc -c < "$WRAPPER_JAR" 2>/dev/null || echo 0)
if [ "$WRAPPER_SIZE" -lt 50000 ]; then
  log "Fetching real gradle-wrapper.jar..."
  # Flutter ships one – copy from local Flutter installation
  FLUTTER_SDK_PATH=$(grep 'flutter.sdk' android/local.properties | cut -d= -f2 | tr -d ' ')
  FLUTTER_WRAPPER="$FLUTTER_SDK_PATH/packages/flutter_tools/gradle/gradle-wrapper.jar"
  if [ -f "$FLUTTER_WRAPPER" ]; then
    cp "$FLUTTER_WRAPPER" "$WRAPPER_JAR"
    ok "Copied gradle-wrapper.jar from Flutter SDK"
  else
    # Try curl as fallback
    curl -fsSL \
      "https://github.com/gradle/gradle/raw/v8.4.0/gradle/wrapper/gradle-wrapper.jar" \
      -o "$WRAPPER_JAR" 2>/dev/null && ok "Downloaded gradle-wrapper.jar" \
      || warn "Could not fetch gradle-wrapper.jar – Flutter will handle it on first run."
  fi
fi

# ── 4. Get Flutter packages ───────────────────────────────────────────────────
log "Running flutter pub get..."
flutter pub get
ok "Dependencies installed"

# ── 5. App icon ───────────────────────────────────────────────────────────────
ICON="assets/images/gamepad.png"
ICON_SIZE=$(wc -c < "$ICON" 2>/dev/null || echo 0)
if [ "$ICON_SIZE" -gt 10000 ]; then
  log "Generating launcher icons from $ICON ..."
  dart run flutter_launcher_icons && ok "Icons generated"
else
  warn "Placeholder icon detected ($ICON_SIZE bytes)."
  warn "Replace assets/images/gamepad.png with your 1024×1024 PNG, then re-run."
fi

# ── 6. Build APK ──────────────────────────────────────────────────────────────
log "Building release APK..."
flutter build apk --release --no-shrink
APK="build/app/outputs/flutter-apk/app-release.apk"
ok "Build complete! APK: $APK"

# ── 7. Install prompt ─────────────────────────────────────────────────────────
if command -v adb &>/dev/null; then
  DEVICES=$(adb devices | grep -v "List" | grep "device$" | wc -l | tr -d ' ')
  if [ "$DEVICES" -gt 0 ]; then
    read -p "$(echo -e "${CYAN}Install on connected device? [y/N]:${NC} ")" INSTALL
    if [[ "$INSTALL" =~ ^[Yy]$ ]]; then
      adb install -r "$APK" && ok "Installed on device!"
    fi
  fi
fi

echo ""
echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}  All done! APK is ready at:${NC}"
echo -e "${GREEN}  $APK${NC}"
echo -e "${GREEN}================================================${NC}"
echo ""
