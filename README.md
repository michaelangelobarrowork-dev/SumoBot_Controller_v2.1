# 🤖 Sumobot Controller

A Flutter-based Bluetooth controller app for Sumobot robots.  
Designed for **landscape orientation** with a joystick, speed control, and Bluetooth device scanner.

---

## 📱 Screenshots / UI Overview

| Screen | Description |
|--------|-------------|
| Splash | Boot animation with progress bar |
| Controller (Disconnected) | Joystick + speed buttons, Connect button in header |
| Bluetooth Dialog | Scrollable device list with signal strength |
| Controller (Connected) | Full control with device name shown in header |

### Speed Modes
- **1 – SLOW** (green)
- **2 – MEDIUM** (orange)
- **3 – FAST** (red)

### Joystick Swipe Directions → Bluetooth Commands
| Gesture | Direction | Command Sent |
|---------|-----------|--------------|
| Swipe Up | Forward | `F{speed}\n` |
| Swipe Down | Backward | `B{speed}\n` |
| Swipe Left | Left | `L{speed}\n` |
| Swipe Right | Right | `R{speed}\n` |
| Release | Stop | `S\n` |
| Speed button | Set speed | `V{speed}\n` |

---

## 🛠 Prerequisites

### 1. Install Flutter SDK

```bash
# Download Flutter 3.22.x (stable)
# https://docs.flutter.dev/get-started/install

# Verify installation
flutter --version
flutter doctor
```

Make sure `flutter doctor` shows ✅ for:
- Flutter SDK
- Android toolchain
- Android Studio (or VS Code with Flutter extension)

### 2. Install Android Studio

Download from: https://developer.android.com/studio

During setup, install:
- Android SDK (API 34 recommended)
- Android SDK Build-Tools 34.0.0
- Android SDK Command-line Tools

### 3. Accept Android Licenses

```bash
flutter doctor --android-licenses
# Press 'y' for all prompts
```

---

## 📂 Project Setup

### Step 1 – Clone / Extract the Project

```bash
cd ~/your-workspace
unzip sumobot_controller.zip   # or place the folder here
cd sumobot_controller
```

### Step 2 – Add Your App Icon

Place your `gamepad.png` file inside:

```
sumobot_controller/assets/images/gamepad.png
```

Then generate launcher icons:

```bash
dart pub add --dev flutter_launcher_icons
```

Add this to `pubspec.yaml` (already included in the file):

```yaml
flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/images/gamepad.png"
  min_sdk_android: 21
  adaptive_icon_background: "#060D1F"
  adaptive_icon_foreground: "assets/images/gamepad.png"
```

Then run:

```bash
dart run flutter_launcher_icons
```

> ⚠️ If you skip this step, a default bolt ⚡ icon will be used.

### Step 3 – Install Dependencies

```bash
flutter pub get
```

### Step 4 – Configure local.properties

Inside the `android/` folder, create `local.properties`:

```
sdk.dir=/path/to/your/Android/sdk
flutter.sdk=/path/to/your/flutter
flutter.buildMode=release
flutter.versionName=1.0.0
flutter.versionCode=1
```

**Finding your SDK paths:**
- **Android SDK:** In Android Studio → SDK Manager → copy the SDK path shown at the top
- **Flutter SDK:** Run `which flutter` on Mac/Linux or `where flutter` on Windows; strip `/bin/flutter` from the result

**Examples:**

macOS/Linux:
```
sdk.dir=/Users/yourname/Library/Android/sdk
flutter.sdk=/Users/yourname/flutter
```

Windows:
```
sdk.dir=C:\\Users\\yourname\\AppData\\Local\\Android\\sdk
flutter.sdk=C:\\src\\flutter
```

---

## ▶️ Running the App

### On a Physical Android Device (Recommended for Bluetooth)

> ⚠️ Bluetooth does NOT work on emulators. Always test on a real device.

1. Enable Developer Options on your Android device:  
   Settings → About Phone → tap **Build Number** 7 times

2. Enable USB Debugging:  
   Settings → Developer Options → USB Debugging ✅

3. Connect via USB, then:

```bash
flutter devices          # confirm your device appears
flutter run              # run in debug mode
```

### Run in Release Mode (faster, closer to final APK)

```bash
flutter run --release
```

---

## 📦 Building the APK

### Debug APK (for quick testing)

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK (for distribution)

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Fat APK (works on all device architectures)

```bash
flutter build apk --release --no-shrink
```

### Split APKs by ABI (smaller file per device type)

```bash
flutter build apk --split-per-abi --release
```

This produces:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk`   (64-bit ARM — most modern phones)
- `app-x86_64-release.apk`      (x86 emulators)

---

## 📲 Installing the APK on Your Device

### Via ADB (USB connected)

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Manual Install

1. Copy the APK to your phone
2. Open it from Files app
3. Allow "Install from unknown sources" when prompted

---

## 🔵 Bluetooth Setup (Arduino / ESP32 side)

The app sends simple ASCII commands over Classic Bluetooth Serial (SPP).

### Expected Commands

| Command | Meaning |
|---------|---------|
| `F1` | Forward, speed 1 (slow) |
| `F2` | Forward, speed 2 (medium) |
| `F3` | Forward, speed 3 (fast) |
| `B1`–`B3` | Backward |
| `L1`–`L3` | Left |
| `R1`–`R3` | Right |
| `S` | Stop |
| `V1`–`V3` | Set speed only |

All commands are terminated with `\n`.

### Arduino Example Sketch

```cpp
#include <SoftwareSerial.h>

SoftwareSerial BT(10, 11); // RX, TX

int speed = 1;

void setup() {
  Serial.begin(9600);
  BT.begin(9600);
  // Setup motor pins here
}

void loop() {
  if (BT.available()) {
    String cmd = BT.readStringUntil('\n');
    cmd.trim();

    if (cmd.length() == 0) return;

    char dir = cmd[0];
    if (cmd.length() > 1) {
      speed = cmd[1] - '0';  // '1','2','3' → 1,2,3
    }

    Serial.println("CMD: " + cmd);

    if (dir == 'F') { /* move forward at speed */ }
    else if (dir == 'B') { /* move backward */ }
    else if (dir == 'L') { /* turn left */ }
    else if (dir == 'R') { /* turn right */ }
    else if (dir == 'S') { /* stop */ }
    else if (dir == 'V') { speed = cmd[1] - '0'; }
  }
}
```

### Pairing the Bluetooth Module

1. Power on your Sumobot
2. Pair HC-05 / HC-06 / ESP32 via Android Settings → Bluetooth
   - Default PIN is usually `1234` or `0000`
3. Open the app → tap **Connect** → **Scan for Devices**
4. Select your device from the list

---

## 🗂 Project Structure

```
sumobot_controller/
├── lib/
│   ├── main.dart                        # App entry, landscape lock
│   ├── theme/
│   │   └── app_theme.dart               # Colors, dark theme
│   ├── models/
│   │   └── bluetooth_device_model.dart  # Device model + signal strength
│   ├── services/
│   │   └── bluetooth_service.dart       # BT scan, connect, send commands
│   ├── screens/
│   │   ├── splash_screen.dart           # Boot animation
│   │   └── controller_screen.dart       # Main control UI
│   └── widgets/
│       ├── bluetooth_dialog.dart        # Scrollable BT device picker
│       ├── joystick_widget.dart         # Drag joystick with snapping
│       ├── speed_control_widget.dart    # 1/2/3 speed buttons
│       └── speed_indicator_card.dart   # Center speed display card
├── assets/
│   ├── images/
│   │   └── gamepad.png                  # ← Place your icon here
│   └── fonts/
│       └── (optional custom fonts)
├── android/
│   ├── app/
│   │   ├── build.gradle                 # minSdk 21, targetSdk 34
│   │   └── src/main/
│   │       ├── AndroidManifest.xml      # BT permissions, landscape lock
│   │       └── kotlin/…/MainActivity.kt
│   ├── build.gradle
│   ├── gradle.properties
│   └── settings.gradle
├── pubspec.yaml                         # Dependencies
└── README.md                            # This file
```

---

## 🐛 Troubleshooting

### "flutter: command not found"
Add Flutter to PATH:
```bash
export PATH="$PATH:/path/to/flutter/bin"
```
Add this line to `~/.bashrc` or `~/.zshrc` to make it permanent.

### "SDK not found" during build
Make sure `android/local.properties` has the correct `sdk.dir` path.

### Bluetooth not scanning
- Grant Location & Bluetooth permissions when prompted
- On Android 12+, grant **Nearby Devices** permission in Settings → Apps → Sumobot → Permissions
- Make sure your Sumobot's Bluetooth module is powered on and in pairing mode

### App crashes on launch
Run with:
```bash
flutter run --verbose
```
Check the console output for the exact error.

### APK won't install ("App not installed")
- Uninstall any previous version first: `adb uninstall com.sumobot.controller`
- Then reinstall: `adb install app-release.apk`

---

## 📋 Version Info

| Tool | Version Used |
|------|-------------|
| Flutter | 3.22.x (stable) |
| Dart | 3.4.x |
| Kotlin | 1.9.22 |
| AGP (Android Gradle Plugin) | 8.2.2 |
| Gradle | 8.4 |
| compileSdk | 34 |
| minSdk | 21 (Android 5.0+) |
| targetSdk | 34 |
| `flutter_bluetooth_serial` | ^0.4.0 |
| `permission_handler` | ^11.3.1 |

---

## 📄 License

MIT — Free to use and modify for personal and educational purposes.
