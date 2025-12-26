# Run (Web)

This project is Flutter. Expo/React Native cannot run it.

Prereq: install Flutter SDK and ensure `flutter` is on PATH.

```powershell
cd D:\App_English
flutter doctor -v
flutter config --enable-web
flutter create .
flutter pub get
flutter run -d chrome
```

Notes
- On web, Ads / In-App Purchases / native TTS are stubbed (no-op) so the app can compile and run.
- Admin tab is hidden by default; enable it from Profile → "Enable Admin Mode".

# movie_clip_english_mvp

Single-screen Flutter MVP for learning English with short movie clips.

## What it does (Step 1)
- Plays a local MP4 clip (manual play; no autoplay)
- User types what they heard in English, then Turkish meaning
- Each input is locked after submit and checked against hardcoded accepted answers
- After both submits, shows the correct English + Turkish and a Next button (no action)

## Required asset
- Put a short MP4 at `assets/sample.mp4` (replace the placeholder file).

## Run (PowerShell)
Assumes Flutter SDK is installed and on PATH.

```powershell
flutter pub get
flutter run
```
