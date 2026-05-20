# Run PulseOps AI on Android (Mobile)

## One-time setup

### 1. Install Android Studio

Download: https://developer.android.com/studio

During setup, install:

- **Android SDK**
- **Android SDK Platform-Tools**
- **Android Emulator** (optional but useful)

### 2. Accept Android licenses

```powershell
flutter doctor --android-licenses
```

(Type `y` for each prompt.)

### 3. Check Flutter

```powershell
flutter doctor
```

Fix anything marked with `X` under **Android toolchain**.

---

## Option A: Android Emulator (easiest on PC)

### 1. Create a virtual phone

1. Open **Android Studio**
2. **More Actions** → **Virtual Device Manager**
3. **Create Device** → pick **Pixel 7** (or any phone)
4. Download a system image (e.g. **API 34**) → Finish
5. Press **Play** ▶ to start the emulator

### 2. Start backend (Terminal 1)

```powershell
C:\Users\Zohaib\PulseOpsAI\scripts\run_backend.bat
```

Leave it running. API is on port **8000**.

### 3. Run the app (Terminal 2)

```powershell
C:\Users\Zohaib\PulseOpsAI\scripts\run_frontend_android.bat
```

Or manually:

```powershell
cd C:\Users\Zohaib\PulseOpsAI\frontend\pulseops_app
flutter run --dart-define=PULSEOPS_API=http://10.0.2.2:8000
```

`10.0.2.2` is the emulator’s special address for your PC’s `localhost`.

First build can take **5–10 minutes**.

---

## Option B: Physical Android phone (USB)

### 1. Enable Developer Mode on phone

1. **Settings** → **About phone**
2. Tap **Build number** 7 times
3. **Settings** → **Developer options** → enable **USB debugging**

### 2. Connect USB

Plug phone into PC. Allow **USB debugging** when prompted.

```powershell
flutter devices
```

You should see your phone listed.

### 3. Same Wi‑Fi + PC IP for API

Phone cannot use `127.0.0.1` — it must use your **PC’s Wi‑Fi IP**:

```powershell
ipconfig
```

Example: `IPv4 Address. . . : 192.168.1.50`

### 4. Start backend

```powershell
C:\Users\Zohaib\PulseOpsAI\scripts\run_backend.bat
```

Uses `--host 0.0.0.0` so the phone can reach it.

### 5. Run app on phone

```powershell
cd C:\Users\Zohaib\PulseOpsAI\frontend\pulseops_app
flutter run --dart-define=PULSEOPS_API=http://192.168.1.50:8000
```

Replace `192.168.1.50` with **your** IP.

**Firewall:** If the app shows MOCK/offline, allow **Python** through Windows Firewall on port 8000.

---

## Option C: Physical phone (wireless debugging)

Android 11+ can pair without USB after initial setup. In Developer options → **Wireless debugging** → pair with Android Studio.

Then use the same `flutter run` command with your PC IP as in Option B.

---

## iPhone (iOS)

Requires a **Mac** with Xcode. Not supported from Windows alone.

---

## Quick reference

| Where app runs | Backend URL in `flutter run` |
|----------------|------------------------------|
| Android emulator | `http://10.0.2.2:8000` |
| Physical phone (Wi‑Fi) | `http://YOUR_PC_IP:8000` |
| Chrome / Windows desktop | `http://127.0.0.1:8000` |

## Troubleshooting

| Problem | Fix |
|---------|-----|
| No devices | Start emulator or enable USB debugging |
| App shows MOCK | Wrong API URL or backend not running |
| `INSTALL_FAILED` | `flutter clean` then `flutter pub get` |
| Slow first build | Normal; wait for `Syncing files to device` |

## Useful commands

```powershell
flutter devices
flutter emulators
flutter emulators --launch Pixel_7_API_34
flutter run -d chrome
```
