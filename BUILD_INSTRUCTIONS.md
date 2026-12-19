# تعليمات بناء التطبيق | Build Instructions

## ⚠️ ملاحظة مهمة
جهازك الحالي لا يحتوي على Android SDK، لذلك لا يمكن بناء APK محلياً.

## ✅ الحل الموصى به: استخدام GitHub Actions

التطبيق يحتوي على workflows جاهزة لبناء APK و IPA تلقائياً!

### الخطوات:

#### 1️⃣ ارفع الكود على GitHub
```powershell
cd "w:\Mostawa\student-app"
git add .
git commit -m "Prepare for production build"
git push origin main
```

#### 2️⃣ بناء Android APK
1. اذهب إلى GitHub repository بتاعك
2. اضغط على تبويب **Actions**
3. اختار **"Build Android Release (.apk)"**
4. اضغط **"Run workflow"**
5. انتظر 5-10 دقائق
6. حمّل ملف `Mostawa-Student-Android.apk` من Artifacts

#### 3️⃣ بناء iOS IPA
1. في تبويب **Actions**
2. اختار **"Build iOS Release (.ipa)"**
3. اضغط **"Run workflow"**
4. انتظر 10-15 دقيقة
5. حمّل ملف `Mostawa-Student-iOS.ipa` من Artifacts

---

## 🔧 بدائل أخرى:

### البديل 1: تثبيت Android Studio
1. حمّل Android Studio من: https://developer.android.com/studio
2. ثبّت Android SDK
3. شغّل: `flutter doctor --android-licenses`
4. بعدها شغّل: `flutter build apk --release`

### البديل 2: استخدام جهاز آخر
- استخدم جهاز فيه Android Studio مثبت
- أو استخدم Mac لبناء iOS

---

## 📦 الملفات الناتجة

بعد البناء على GitHub Actions:

### Android:
- **Mostawa-Student-Android.apk** - جاهز للتثبيت مباشرة
- حجم متوقع: ~20-30 MB

### iOS:
- **Mostawa-Student-iOS.ipa** - يحتاج توقيع قبل التثبيت
- **Mostawa-Student-iOS-Runner.app.zip** - نسخة .app

---

## ✅ ما تم إعداده:

- ✅ إزالة كل البيانات التجريبية
- ✅ ضبط إعدادات الإنتاج
- ✅ تعطيل debug mode
- ✅ إعدادات HTTPS
- ✅ دعم اللغتين (عربي/إنجليزي)
- ✅ الوضع الداكن والفاتح
- ✅ Workflows جاهزة على GitHub

---

## 📝 ملاحظات مهمة:

1. **Android**: الـ APK الناتج من GitHub Actions غير موقّع رسمياً
   - للتوقيع، محتاج تعمل keystore وتضيفه في GitHub Secrets
   - أو ابني محلياً بعد تثبيت Android Studio

2. **iOS**: الـ IPA الناتج غير موقّع
   - محتاج Mac + Xcode + Apple Developer Account للتوقيع
   - أو استخدم Fastlane للتوقيع التلقائي

3. **للنشر على المتاجر**:
   - Google Play: محتاج AAB موقّع
   - App Store: محتاج IPA موقّع + Xcode

---

## 🎯 الخطوات التالية:

1. ✅ ارفع الكود على GitHub
2. ✅ شغّل workflows من Actions
3. ✅ حمّل الملفات الناتجة
4. 📱 اختبر على جهاز حقيقي
5. 📝 جهّز للنشر على المتاجر

**التطبيق جاهز للإنتاج! 🚀**
