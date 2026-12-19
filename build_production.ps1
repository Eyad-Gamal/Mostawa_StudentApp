# Mostawa Student App - Production Build Script
# سكريبت لبناء التطبيق للإنتاج

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   Mostawa Student App - Production Build" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Check if Flutter is installed
Write-Host "🔍 Checking Flutter installation..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version
    Write-Host "✅ Flutter is installed" -ForegroundColor Green
} catch {
    Write-Host "❌ Flutter is not installed or not in PATH" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Clean project
Write-Host "🧹 Cleaning project..." -ForegroundColor Yellow
flutter clean
Write-Host "✅ Project cleaned" -ForegroundColor Green
Write-Host ""

# Get dependencies
Write-Host "📦 Getting dependencies..." -ForegroundColor Yellow
flutter pub get
Write-Host "✅ Dependencies installed" -ForegroundColor Green
Write-Host ""

# Build Android APK
Write-Host "🤖 Building Android APK..." -ForegroundColor Yellow
flutter build apk --release

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Android APK built successfully!" -ForegroundColor Green
    Write-Host "📍 Location: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Cyan
} else {
    Write-Host "❌ Android APK build failed" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Build Android App Bundle
Write-Host "🤖 Building Android App Bundle (AAB)..." -ForegroundColor Yellow
flutter build appbundle --release

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Android App Bundle built successfully!" -ForegroundColor Green
    Write-Host "📍 Location: build\app\outputs\bundle\release\app-release.aab" -ForegroundColor Cyan
} else {
    Write-Host "❌ Android App Bundle build failed" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "✅ Build completed successfully!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📦 Output files:" -ForegroundColor Yellow
Write-Host "   - APK: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor White
Write-Host "   - AAB: build\app\outputs\bundle\release\app-release.aab" -ForegroundColor White
Write-Host ""
Write-Host "📝 Next steps:" -ForegroundColor Yellow
Write-Host "   1. Test the APK on a real device" -ForegroundColor White
Write-Host "   2. Upload AAB to Google Play Console" -ForegroundColor White
Write-Host "   3. For iOS: Run 'flutter build ios --release' on a Mac" -ForegroundColor White
Write-Host ""
Write-Host "⚠️  Important: Make sure you have configured:" -ForegroundColor Yellow
Write-Host "   - API URL in lib/core/config/app_config.dart" -ForegroundColor White
Write-Host "   - Signing key in android/key.properties" -ForegroundColor White
Write-Host ""
