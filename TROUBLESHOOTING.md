# 🔧 Troubleshooting Guide

## Build Errors

---

### ❌ `flutter: command not found`
**Fix:** Add Flutter to your PATH.
```bash
# macOS/Linux – add to ~/.zshrc or ~/.bashrc:
export PATH="$PATH:/path/to/flutter/bin"
source ~/.zshrc

# Windows – add to System Environment Variables:
# C:\src\flutter\bin
```

---

### ❌ `sdk.dir not set in local.properties` or `flutter.sdk not set`
**Fix:** Create/edit `android/local.properties`:
```properties
sdk.dir=/Users/yourname/Library/Android/sdk
flutter.sdk=/Users/yourname/flutter
flutter.buildMode=release
flutter.versionName=1.0.0
flutter.versionCode=1
```

**Finding your paths:**
- Flutter SDK: run `which flutter` (Mac/Linux) or `where flutter` (Windows), then remove `/bin/flutter`
- Android SDK: open Android Studio → SDK Manager → copy the path shown at top

---

### ❌ `Gradle wrapper jar not found` or `gradlew: Permission denied`
**Fix:**
```bash
chmod +x android/gradlew

# If the wrapper jar is missing/corrupt, copy from Flutter SDK:
cp $(flutter --version | grep -oP '(?<=at ).*(?=/bin)')/packages/flutter_tools/gradle/gradle-wrapper.jar \
   android/gradle/wrapper/gradle-wrapper.jar

# Or let Flutter regenerate it:
flutter clean && flutter pub get
```

---

### ❌ `Could not resolve com.android.tools.build:gradle:8.2.2`
**Fix:** Check your internet connection. Gradle needs to download dependencies.
If behind a proxy, set `JAVA_OPTS`:
```bash
export JAVA_OPTS="-Dhttps.proxyHost=your.proxy -Dhttps.proxyPort=8080"
```

---

### ❌ `Minimum supported Gradle version is X.X. Current version is 8.4`
**Fix:** Edit `android/gradle/wrapper/gradle-wrapper.properties`:
```properties
distributionUrl=https\://services.gradle.org/distributions/gradle-8.6-all.zip
```
Use a version ≥ what the error requires.

---

### ❌ `compileSdkVersion 34 requires JDK 17`
**Fix:** Install JDK 17+:
```bash
# macOS
brew install --cask temurin@17

# Ubuntu/Debian
sudo apt install openjdk-17-jdk
sudo update-alternatives --config java  # select java 17
```
Set JAVA_HOME:
```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 17)  # macOS
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64  # Ubuntu
```

---

### ❌ `flutter_bluetooth_serial: SDK version mismatch`
**Fix:** Ensure `minSdkVersion` is 21 in `android/app/build.gradle`:
```gradle
defaultConfig {
    minSdk 21
    ...
}
```
flutter_bluetooth_serial requires Android 5.0+ (API 21).

---

### ❌ `BLUETOOTH_SCAN / BLUETOOTH_CONNECT permission denied at runtime`
**Fix:** On Android 12+, these permissions must be granted at runtime.
The app requests them automatically on scan start, but if denied:
1. Go to **Settings → Apps → Sumobot → Permissions**
2. Enable **Nearby devices** and **Location**

---

### ❌ `MissingPluginException (No implementation found for method...)`
This means the plugin wasn't linked properly.
**Fix:**
```bash
flutter clean
flutter pub get
flutter run
```

---

### ❌ `App crashes immediately on launch`
Run in debug mode to see the full stack trace:
```bash
flutter run --verbose 2>&1 | tee build_log.txt
```
Then search `build_log.txt` for `FATAL` or `Exception`.

---

### ❌ `adb: failed to install ... INSTALL_FAILED_ALREADY_EXISTS`
**Fix:** Uninstall the old version first:
```bash
adb uninstall com.sumobot.controller
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

### ❌ `adb: command not found`
**Fix:** Add Android platform-tools to PATH:
```bash
# macOS/Linux
export PATH="$PATH:$ANDROID_HOME/platform-tools"

# Windows
# Add C:\Users\yourname\AppData\Local\Android\Sdk\platform-tools
```

---

## Bluetooth Issues

---

### 🔵 App says "Disconnected" even after pairing
HC-05/HC-06 modules require **Classic Bluetooth (SPP)**, not BLE.
Make sure your module is **HC-05 or HC-06**, not an ESP32-BLE-only build.
For ESP32, use the `BluetoothSerial` library (Classic BT), not BLE.

---

### 🔵 Device not showing in scan
1. Make sure your Sumobot is **powered on** and the Bluetooth LED is **blinking** (pairing mode)
2. First **pair the device** in Android Settings → Bluetooth → Pair new device
3. Then open the app → Scan for Devices (paired devices appear immediately)

---

### 🔵 Connection keeps dropping
- Check your power supply — Bluetooth modules reset if voltage dips below 3.3V
- Add a 100µF capacitor across VCC/GND near the BT module
- Keep the phone within **10 meters** of the robot (HC-06 range)

---

### 🔵 Commands not reaching Arduino
- Confirm baud rate matches: both app and Arduino must use `9600` (default)
- Use `Serial.println()` in Arduino to echo received commands for debugging
- Confirm the TX/RX wires aren't swapped (Arduino TX → HC-05 RX, Arduino RX → HC-05 TX)

---

## Icon Issues

---

### 🎨 Icon still shows the default blue circle after adding gamepad.png
Run:
```bash
dart run flutter_launcher_icons
flutter build apk --release
```
Then reinstall:
```bash
adb uninstall com.sumobot.controller
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

### 🎨 `flutter_launcher_icons: image file not found`
Make sure your file is exactly at:
```
sumobot_controller/assets/images/gamepad.png
```
And `pubspec.yaml` has:
```yaml
flutter_launcher_icons:
  image_path: "assets/images/gamepad.png"
```

---

## Still Stuck?

Run the full doctor check:
```bash
flutter doctor -v
```
This shows every missing component with instructions.
