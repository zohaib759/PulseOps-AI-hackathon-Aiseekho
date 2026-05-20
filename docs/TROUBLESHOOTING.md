# PulseOps AI — Troubleshooting

## Backend errors

### `ModuleNotFoundError: No module named 'routes'` or `'agents'`

**Cause:** Running uvicorn from the wrong folder.

**Fix:** Always start from the `backend` folder:

```powershell
cd C:\Users\Zohaib\PulseOpsAI\backend
.\venv\Scripts\activate
uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

Or double-click: `scripts\run_backend.bat`

### `pydantic-core` / `link.exe` not found / Rust build failed

**Cause:** You are on **Python 3.14** (or another very new version). There is often **no prebuilt wheel** for `pydantic-core`, so pip compiles from source and needs Visual Studio C++ (`link.exe`).

**Fix (recommended):** Use **Python 3.12** for this project.

```powershell
# Install Python 3.12 from python.org, then:
cd C:\Users\Zohaib\PulseOpsAI\backend
Remove-Item -Recurse -Force venv
py -3.12 -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

Or run: `scripts\run_backend.bat` (it tries `py -3.12` automatically).

Check your version:

```powershell
python --version
py -0p
# Should show 3.11.x or 3.12.x STABLE — not 3.14+, not 3.12.0a5 (alpha)
```

### `Invalid version: '0.dev0'` after pip upgrade (Python 3.12.0a5)

**Cause:** `py -3.12` points to an **old alpha** (`3.12.0a5`), not stable 3.12. New pip (26.x) breaks on that runtime.

**Fix:**

1. Install **stable** Python 3.12: https://www.python.org/downloads/release/python-3129/
2. Remove the broken venv and recreate:

```powershell
cd C:\Users\Zohaib\PulseOpsAI\backend
Remove-Item -Recurse -Force venv
py -0p
# Use the path for 3.12.x WITHOUT "alpha" — e.g.:
py -3.12 -m venv venv
.\venv\Scripts\activate
python --version
# Must NOT say "alpha" — e.g. Python 3.12.9

python -m pip install "pip>=24,<26"
pip install -r requirements.txt
uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

If alpha is still the only 3.12, uninstall it from Windows Settings → Apps, then install stable 3.12 from python.org.

**Alternative:** Install [Visual Studio Build Tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/) with “Desktop development with C++” (heavy; Python 3.12 is easier).

### `pandas` / Meson / `vswhere.exe` build failed on Windows

**Cause:** `pandas` was listed in requirements but is not used by PulseOps (CSV uses the stdlib `csv` module). Older pins tried to compile pandas from source.

**Fix:** Pull latest `requirements.txt` (pandas removed), then:

```powershell
pip install -r requirements.txt
```

### `pip` / `uvicorn` not recognized

**Fix:**

```powershell
cd C:\Users\Zohaib\PulseOpsAI\backend
python -m venv venv
.\venv\Scripts\activate
python -m pip install -r requirements.txt
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

### Port 8000 already in use

**Fix:** Use another port:

```powershell
uvicorn main:app --reload --port 8001
```

Then run Flutter with `--dart-define=PULSEOPS_API=http://127.0.0.1:8001`

---

## Flutter errors

### App opens then closes immediately

**Common causes:**

1. **Double-clicking a `.exe`** from `build\` without running via Flutter — use `scripts\run_frontend.bat` instead.
2. **Google Fonts / network** — fixed: app now uses system fonts only. Run `flutter pub get` again.
3. **Crash on startup** — run from terminal so you see the error:

```powershell
cd C:\Users\Zohaib\PulseOpsAI\frontend\pulseops_app
flutter pub get
flutter run -d chrome --dart-define=PULSEOPS_API=http://127.0.0.1:8000
```

Or: `scripts\run_frontend.bat` → choose **1** (Chrome).

**Do not** close the terminal while the app runs — it shows red crash logs if something fails.

4. **Android emulator** — use API URL `http://10.0.2.2:8000` not `127.0.0.1`.

---

### `CardTheme` can't be assigned to `CardThemeData`

**Fixed** in `lib/theme/app_theme.dart`. Run `flutter pub get` again.

### "Not a valid Flutter project" / missing `android` folder

**Fix:**

```powershell
cd C:\Users\Zohaib\PulseOpsAI\frontend\pulseops_app
flutter create . --project-name pulseops_app
flutter pub get
```

Or run: `scripts\setup_flutter.bat`

### `flutter` is not recognized

Install Flutter: https://docs.flutter.dev/get-started/install/windows  
Then restart the terminal.

### App shows MOCK / can't reach API

1. Start the backend first (`run_backend.bat`)
2. Open http://127.0.0.1:8000 in a browser — you should see JSON
3. Use the correct API URL:
   - **Chrome / Windows desktop:** `http://127.0.0.1:8000`
   - **Android emulator:** `http://10.0.2.2:8000`

```powershell
flutter run -d chrome --dart-define=PULSEOPS_API=http://127.0.0.1:8000
```

### Upload fails with 422

Ensure backend is running. The app sends multipart field name `files` — backend expects that (default).

---

## Still stuck?

Paste the **full error text** from your terminal (backend or Flutter) when asking for help.
