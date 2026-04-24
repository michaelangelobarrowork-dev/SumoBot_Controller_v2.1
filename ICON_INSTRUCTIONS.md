# App Icon Instructions

## Replacing the Default Icon with Your gamepad.png

A **placeholder icon** (`assets/images/gamepad.png`) has been included so the project
builds immediately. To swap in **your own** `gamepad.png`:

### Step 1 – Replace the file

Copy your `gamepad.png` into:

```
sumobot_controller/assets/images/gamepad.png
```

(overwrite the existing placeholder)

**Recommended specs for the icon:**
- Size: at least **1024 × 1024 px**
- Format: PNG with transparency (or solid background)
- The image will be used for both the regular and adaptive icon

### Step 2 – Generate launcher icons

Run this command from inside the project folder:

```bash
dart run flutter_launcher_icons
```

This will auto-generate all the required icon sizes:
- `mipmap-mdpi/ic_launcher.png`       (48×48)
- `mipmap-hdpi/ic_launcher.png`       (72×72)
- `mipmap-xhdpi/ic_launcher.png`      (96×96)
- `mipmap-xxhdpi/ic_launcher.png`     (144×144)
- `mipmap-xxxhdpi/ic_launcher.png`    (192×192)
- Adaptive icon foreground/background layers

### Step 3 – Rebuild the APK

```bash
flutter build apk --release
```

Your custom icon will now appear on the device home screen and app drawer.
