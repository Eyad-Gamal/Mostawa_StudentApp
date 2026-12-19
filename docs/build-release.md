# Mostawa Student App — Production Build & Release Guide

This guide documents how to compile production Android (`.apk` / `.aab`) and iOS (`.ipa` / `.app`) release artifacts for the **Mostawa Student App** (`com.mostawa.student`).

---

## Native Configuration Summary

| Platform | Identifier | App Label | Minimum OS | Permissions | Icons |
| --- | --- | --- | --- | --- | --- |
| **Android** | `com.mostawa.student` | `Mostawa` | API 23 (Android 6.0) | `INTERNET`, `CAMERA`, `ACCESS_NETWORK_STATE` (`usesCleartextTraffic="false"`) | Legacy `mipmap-*` + Adaptive `mipmap-anydpi-v26` |
| **iOS** | `com.mostawa.student` | `Mostawa` | iOS 15.0 (Flutter 3.50+; satisfies `mobile_scanner >= 13.0`) | `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `ITSAppUsesNonExemptEncryption=false` | Opaque RGB `AppIcon.appiconset` (20px–1024px) |

---

## Runtime `--dart-define` Flags

| Flag | Production Value | Notes |
| --- | --- | --- |
| `API_BASE_URL` | `https://scorpio-server.tail7c581d.ts.net:8443/api/v1` | Production Laravel 12 REST API v1 base URL (default; override per environment) |

> Live production API is the only runtime mode — all mock repositories, stub toggles, and demo indicators have been completely removed from the application.

---

## 1. Android Release Build (`.apk` / `.aab`)

### Prerequisites (Windows / macOS / Linux)
1. **Flutter SDK 3.50+** (`C:\src\flutter\bin\flutter.bat` on Windows).
2. **JDK 17** (Eclipse Temurin / OpenJDK 17; required by Android Gradle Plugin & Kotlin JVM 17 target).
3. **Android SDK** (Android Studio or Android Command-Line Tools with `platform-tools`, `build-tools`, and `platforms;android-36`).
4. Verify toolchain:
   ```powershell
   C:\src\flutter\bin\flutter.bat config --android-sdk "<path-to-android-sdk>"
   C:\src\flutter\bin\flutter.bat doctor --android-licenses
   C:\src\flutter\bin\flutter.bat doctor -v
   ```

### Build Production Release APK
```powershell
C:\src\flutter\bin\flutter.bat pub get
C:\src\flutter\bin\flutter.bat test
C:\src\flutter\bin\flutter.bat build apk --release `
  --dart-define=API_BASE_URL=https://scorpio-server.tail7c581d.ts.net:8443/api/v1
```

Output:
- `build/app/outputs/flutter-apk/app-release.apk`

For split-per-ABI smaller APKs:
```powershell
C:\src\flutter\bin\flutter.bat build apk --release --split-per-abi `
  --dart-define=API_BASE_URL=https://scorpio-server.tail7c581d.ts.net:8443/api/v1
```

For Google Play Store App Bundle (`.aab`):
```powershell
C:\src\flutter\bin\flutter.bat build appbundle --release `
  --dart-define=API_BASE_URL=https://scorpio-server.tail7c581d.ts.net:8443/api/v1
```

### Android Release Signing
- **Out-of-the-box testing**: If `android/key.properties` is not present, `android/app/build.gradle.kts` automatically falls back to the debug signing config so `flutter build apk --release` builds and installs cleanly without extra setup.
- **Play Store production signing**: Generate an upload keystore and create `android/key.properties` (git-ignored):
  ```properties
  storePassword=<your-store-password>
  keyPassword=<your-key-password>
  keyAlias=upload
  storeFile=<absolute-or-relative-path-to-upload-keystore.jks>
  ```

### Cloud Android Build (GitHub Actions)
If building from a machine without Android SDK/JDK 17 installed, run **Actions → Build Android Release (.apk)** (`.github/workflows/build_android.yml`) and download the `Mostawa-Student-Android-apk` artifact.

---

## 2. iOS Release Build (`.ipa` / `.app`)

### Option A: Automated macOS Build via GitHub Actions (No Mac Required)
1. Push the repository to GitHub.
2. Open **Actions → Build iOS Release (.ipa)** (`.github/workflows/build_ios.yml`) and click **Run workflow**.
   - Default `api_base_url`: `https://scorpio-server.tail7c581d.ts.net:8443/api/v1`
3. When the `macos-latest` job finishes, download:
   - `Mostawa-Student-iOS-ipa` → `Mostawa-Student-iOS.ipa` (unsigned `.ipa` ready for Sideloadly, AltStore, or Xcode re-signing)
   - `Mostawa-Student-iOS-app` → `Mostawa-Student-iOS-Runner.app.zip`

### Option B: Local macOS Build (Xcode 16+ & CocoaPods)
1. Install dependencies:
   ```bash
   flutter pub get
   flutter test
   (cd ios && pod install --repo-update)
   ```
2. **Unsigned Release Build** (for re-signing / sideloading):
   ```bash
   flutter build ios --release --no-codesign \
     --dart-define=API_BASE_URL=https://scorpio-server.tail7c581d.ts.net:8443/api/v1

   mkdir -p build/ios/ipa-staging/Payload
   cp -R build/ios/iphoneos/Runner.app build/ios/ipa-staging/Payload/Runner.app
   (cd build/ios/ipa-staging && zip -r -y ../Mostawa-Student-iOS.ipa Payload)
   ```
   Output: `build/ios/Mostawa-Student-iOS.ipa`
3. **Signed App Store / TestFlight `.ipa`** (requires Apple Developer Team & Provisioning Profile configured in `ios/Runner.xcworkspace`):
   ```bash
   flutter build ipa --release \
     --dart-define=API_BASE_URL=https://scorpio-server.tail7c581d.ts.net:8443/api/v1
   ```
   Output: `build/ios/ipa/*.ipa`
