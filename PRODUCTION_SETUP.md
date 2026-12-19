# دليل إعداد التطبيق للإنتاج | Production Setup Guide

## خطوات الإعداد للإنتاج | Production Setup Steps

### 1. تكوين عنوان API الخاص بالخادم | Configure Server API URL

قم بتحديث عنوان URL الخاص بالخادم في الملف:
Update the server URL in file:
```
lib/core/config/app_config.dart
```

استبدل `https://api.mostawa.com` بعنوان خادمك الفعلي:
Replace `https://api.mostawa.com` with your actual server URL:

```dart
static const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://your-actual-domain.com/api/v1', // ضع رابط الخادم هنا
);

static const String healthCheckUrl = 'https://your-actual-domain.com/up';
```

### 2. إعداد Android للإنتاج | Android Production Setup

#### أ. إنشاء مفتاح التوقيع | Create Signing Key

```bash
# في Windows PowerShell
keytool -genkey -v -keystore mostawa-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mostawa-key
```

احفظ المعلومات التالية بشكل آمن:
Save the following information securely:
- Key store password
- Key alias: mostawa-key
- Key password

#### ب. تكوين ملف key.properties | Configure key.properties

أنشئ ملف `android/key.properties`:
Create file `android/key.properties`:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=mostawa-key
storeFile=../mostawa-release-key.jks
```

**⚠️ مهم جداً | VERY IMPORTANT:**
- لا ترفع ملف `key.properties` أو ملف `.jks` على Git
- Do NOT commit `key.properties` or `.jks` file to Git
- احفظ نسخة احتياطية آمنة من المفتاح
- Keep a secure backup of the key file

### 3. إعداد iOS للإنتاج | iOS Production Setup

#### متطلبات | Requirements:
- حساب Apple Developer ($99/year)
- جهاز Mac مع Xcode
- Apple Developer Account ($99/year)
- Mac with Xcode

#### خطوات | Steps:
1. افتح المشروع في Xcode:
   Open project in Xcode:
   ```bash
   open ios/Runner.xcworkspace
   ```

2. في Xcode:
   In Xcode:
   - اذهب إلى Signing & Capabilities
   - Go to Signing & Capabilities
   - اختر فريقك من Apple Developer
   - Select your Apple Developer Team
   - تأكد من Bundle Identifier: `com.mostawa.student`
   - Verify Bundle Identifier: `com.mostawa.student`

### 4. بناء التطبيق للإنتاج | Build for Production

#### Android APK:

```bash
# تنظيف المشروع
flutter clean

# تحديث الحزم
flutter pub get

# بناء APK
flutter build apk --release

# الملف سيكون في:
# build/app/outputs/flutter-apk/app-release.apk
```

#### Android App Bundle (للنشر على Google Play):

```bash
flutter build appbundle --release

# الملف سيكون في:
# build/app/outputs/bundle/release/app-release.aab
```

#### iOS IPA (على جهاز Mac):

```bash
# تنظيف المشروع
flutter clean

# تحديث الحزم
flutter pub get

# بناء iOS
flutter build ios --release

# بعد ذلك في Xcode:
# 1. افتح ios/Runner.xcworkspace
# 2. Product > Archive
# 3. Distribute App > App Store Connect أو Ad Hoc
```

### 5. فحص ما قبل الإنتاج | Pre-Production Checklist

✅ **تم إزالة جميع البيانات التجريبية | All mock data removed**
- لا توجد بيانات تجريبية في الكود
- No mock data in code
- جميع البيانات تأتي من API
- All data comes from API

✅ **الأمان | Security**
- تم تعطيل cleartext traffic في Android
- Cleartext traffic disabled in Android
- HTTPS فقط
- HTTPS only
- آمن التخزين المحلي باستخدام flutter_secure_storage
- Secure local storage using flutter_secure_storage

✅ **الأداء | Performance**
- تم بناء التطبيق بوضع release
- App built in release mode
- لا توجد debug prints
- No debug prints
- تم تفعيل obfuscation (اختياري)
- Obfuscation enabled (optional)

✅ **الواجهة | UI**
- تم إخفاء debug banner
- Debug banner hidden
- دعم كامل للغة العربية والإنجليزية
- Full Arabic and English support
- دعم الوضع الداكن والفاتح
- Dark and light mode support

### 6. اختبار ما قبل النشر | Pre-Release Testing

قبل النشر، اختبر:
Before release, test:

- ✅ تسجيل الدخول والخروج
- ✅ Login and logout
- ✅ جميع الشاشات الرئيسية
- ✅ All main screens
- ✅ مسح QR Code
- ✅ QR Code scanning
- ✅ رفع الملفات
- ✅ File uploads
- ✅ الإشعارات
- ✅ Notifications
- ✅ تبديل اللغة
- ✅ Language switching
- ✅ تبديل الثيم
- ✅ Theme switching

### 7. النشر | Deployment

#### Google Play Store:
1. إنشاء حساب Google Play Console
2. رفع AAB file
3. ملء معلومات التطبيق
4. إضافة Screenshots
5. تقديم للمراجعة

#### Apple App Store:
1. إنشاء App في App Store Connect
2. رفع Build من Xcode
3. ملء معلومات التطبيق
4. إضافة Screenshots
5. تقديم للمراجعة

### 8. بعد النشر | Post-Release

- راقب التعليقات والتقييمات
- Monitor reviews and ratings
- راقب Crash reports
- Monitor crash reports
- جهز خطة للتحديثات
- Prepare update plan

## ملاحظات مهمة | Important Notes

1. **عنوان API**: تأكد من تحديث عنوان API في `app_config.dart`
2. **مفتاح التوقيع**: احتفظ بنسخة آمنة من مفتاح التوقيع
3. **الاختبار**: اختبر التطبيق جيداً قبل النشر
4. **النسخ الاحتياطية**: احتفظ بنسخ احتياطية من جميع المفاتيح والإعدادات

## الدعم | Support

للدعم الفني، تواصل مع فريق التطوير.
For technical support, contact the development team.

---

**تم إعداد التطبيق بالكامل للإنتاج ✅**
**Application fully prepared for production ✅**
