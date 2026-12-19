# دليل البدء السريع للإنتاج | Quick Start Production Guide

## خطوات سريعة لبناء التطبيق | Quick Steps to Build App

### 1️⃣ تحديث عنوان الخادم | Update Server URL

افتح `lib/core/config/app_config.dart` وحدث:
Open `lib/core/config/app_config.dart` and update:

```dart
defaultValue: 'https://YOUR-SERVER-URL.com/api/v1'
```

### 2️⃣ إنشاء مفتاح التوقيع لـ Android | Create Android Signing Key

```powershell
# في PowerShell
keytool -genkey -v -keystore mostawa-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias mostawa-key
```

أنشئ ملف `android/key.properties`:
Create `android/key.properties`:

```properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=mostawa-key
storeFile=../mostawa-release-key.jks
```

### 3️⃣ بناء التطبيق | Build App

#### طريقة أسرع | Fastest Way:

```powershell
# في PowerShell
.\build_production.ps1
```

#### أو يدوياً | Or Manually:

```powershell
flutter clean
flutter pub get
flutter build apk --release
flutter build appbundle --release
```

### 4️⃣ ملفات الإخراج | Output Files

- **APK للتثبيت المباشر:**
  `build\app\outputs\flutter-apk\app-release.apk`

- **AAB للنشر على Google Play:**
  `build\app\outputs\bundle\release\app-release.aab`

### 5️⃣ اختبار APK | Test APK

1. انسخ ملف `app-release.apk` للموبايل
2. ثبت التطبيق
3. اختبر جميع الوظائف
4. تأكد من الاتصال بالخادم

### 6️⃣ iOS (يتطلب Mac) | iOS (Requires Mac)

```bash
flutter build ios --release
# ثم افتح Xcode وقم بعمل Archive
```

---

## ملاحظات مهمة ⚠️ | Important Notes

### ✅ تم إعداده مسبقاً | Pre-configured:
- ✅ إزالة جميع البيانات التجريبية
- ✅ Removed all mock data
- ✅ تعطيل debug banner
- ✅ Debug banner disabled
- ✅ إعدادات أمان HTTPS
- ✅ HTTPS security settings
- ✅ دعم اللغة العربية والإنجليزية
- ✅ Arabic & English support
- ✅ الوضع الداكن والفاتح
- ✅ Dark & light mode

### 📝 يجب تحديثه | Must Update:
- 🔴 عنوان API في `app_config.dart`
- 🔴 API URL in `app_config.dart`
- 🔴 مفتاح التوقيع في `android/key.properties`
- 🔴 Signing key in `android/key.properties`

---

## استكشاف الأخطاء | Troubleshooting

### خطأ: "No key.properties file"
➡️ أنشئ ملف `android/key.properties` كما في الخطوة 2

### خطأ: "Flutter command not found"
➡️ تأكد من تثبيت Flutter وإضافته للـ PATH

### خطأ في البناء
➡️ جرب:
```powershell
flutter clean
flutter pub get
flutter build apk --release
```

---

## التواصل | Contact

للدعم الفني أو الاستفسارات، تواصل مع فريق التطوير.
For technical support or inquiries, contact the development team.

**جاهز للإنتاج! 🚀 | Ready for Production! 🚀**
