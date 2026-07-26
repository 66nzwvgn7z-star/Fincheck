# 🚀 دليل البدء السريع - Quick Start Guide

## المتطلبات الأساسية

### 1. تثبيت Flutter
```bash
# تأكد من تثبيت Flutter 3.16+
flutter --version

# إذا لم يكن مثبتاً، حمّله من:
# https://flutter.dev/docs/get-started/install
```

### 2. التحقق من التثبيت
```bash
flutter doctor

# يجب أن تظهر:
# ✅ Flutter
# ✅ Android toolchain
# ✅ Android Studio
# ✅ VS Code (اختياري)
```

---

## الخطوة 1: إعداد Supabase (10 دقائق)

### 1.1 إنشاء حساب Supabase
1. اذهب إلى: https://supabase.com
2. اضغط "Start your project"
3. سجل دخول بحساب GitHub
4. اضغط "New Project"

### 1.2 إنشاء المشروع
```
Name: FinTrack
Database Password: [اختر كلمة مرور قوية واحفظها]
Region: West EU (الأقرب لمصر)
Pricing Plan: Free
```

### 1.3 إعداد قاعدة البيانات
1. في لوحة Supabase، اذهب إلى **SQL Editor** (القائمة اليسرى)
2. اضغط **New query**
3. انسخ محتوى `database/schema.sql` بالكامل
4. اضغط **Run** أو `Ctrl+Enter`

### 1.4 الحصول على المفاتيح
1. اذهب إلى **Settings** ⚙️ > **API**
2. انسخ:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public key**: `eyJhbGc...` (يبدأ بـ eyJ)

### 1.5 تحديث الكود
افتح الملف `lib/core/constants/app_constants.dart` واستبدل:

```dart
class AppConstants {
  // Supabase Configuration
  static const String supabaseUrl = 'https://xxxxx.supabase.co'; // ضع رابطك هنا
  static const String supabaseAnonKey = 'eyJhbGc...'; // ضع مفتاحك هنا
  
  // ... باقي الكود
}
```

---

## الخطوة 2: إعداد Firebase (10 دقائق)

### 2.1 إنشاء مشروع Firebase
1. اذهب إلى: https://console.firebase.google.com
2. اضغط **Add project**
3. املأ:
   ```
   Project name: FinTrack
   Google Analytics: Enable
   Analytics account: Create new
   ```

### 2.2 إضافة تطبيق Android
1. في صفحة المشروع، اضغط على أيقونة **Android**
2. املأ:
   ```
   Package name: com.fintrack.app
   App nickname: FinTrack
   ```
3. للحصول على SHA-1:
   ```bash
   # في مجلد المشروع
   cd android
   ./gradlew signingReport
   ```
4. اضغط **Register app**
5. حمّل `google-services.json`
6. انقل الملف إلى: `android/app/google-services.json`

### 2.3 إضافة تطبيق iOS (Mac فقط)
1. اضغط على أيقونة **iOS**
2. املأ:
   ```
   Bundle ID: com.fintrack.app
   App nickname: FinTrack
   ```
3. اضغط **Register app**
4. حمّل `GoogleService-Info.plist`
5. انقل الملف إلى: `ios/Runner/GoogleService-Info.plist`

### 2.4 تفعيل Cloud Messaging
1. في Firebase Console، اذهب إلى **Project Settings** ⚙️
2. اختر تبويب **Cloud Messaging**
3. فعّل **Cloud Messaging API**

---

## الخطوة 3: تثبيت الاعتماديات (2 دقيقة)

```bash
# في مجلد المشروع
cd fintrack

# تثبيت الحزم
flutter pub get

# يجب أن ترى:
# Got dependencies!
```

---

## الخطوة 4: تشغيل التطبيق (3 دقائق)

### 4.1 للأندرويد

#### خيار 1: Emulator
```bash
# عرض الأجهزة المتاحة
flutter emulators

# تشغيل emulator
flutter emulators --launch pixel_4

# تشغيل التطبيق
flutter run
```

#### خيار 2: جهاز حقيقي
```bash
# فعّل USB Debugging على الهاتف
# وصّل الهاتف بالكمبيوتر

# عرض الأجهزة المتصلة
flutter devices

# تشغيل التطبيق
flutter run -d <device_id>
```

### 4.2 للآيفون (Mac فقط)

#### خيار 1: Simulator
```bash
# فتح Simulator
open -a Simulator

# تشغيل التطبيق
flutter run
```

#### خيار 2: جهاز حقيقي
```bash
# وصّل الآيفون بالكمبيوتر
# افتح Xcode واختر جهازك

# تشغيل التطبيق
flutter run -d <device_id>
```

---

## الخطوة 5: اختبار التطبيق (5 دقائق)

### 5.1 إنشاء حساب تجريبي
1. عند فتح التطبيق، اضغط **تخطي**
2. اضغط **إنشاء حساب جديد**
3. املأ:
   ```
   الاسم: أحمد محمد
   البريد: test@example.com
   كلمة المرور: 123456
   ```
4. اختر **مستخدم عادي**
5. فعّل الأذونات المطلوبة

### 5.2 إضافة حساب
1. اضغط على أيقونة **الحسابات** في الأسفل
2. اضغط **+** لإضافة حساب
3. اختر **فودافون كاش**
4. املأ:
   ```
   اسم الحساب: حسابي الرئيسي
   رقم الحساب: 01012345678
   الرصيد: 1000
   ```

### 5.3 إضافة معاملة يدوياً
1. اضغط **+** في الأسفل
2. اختر **مصروف**
3. املأ:
   ```
   المبلغ: 50
   الوصف: غداء
   التصنيف: طعام وشراب
   ```
4. اضغط **حفظ**

---

## الخطوة 6: بناء نسخة الإنتاج (5 دقائق)

### 6.1 للأندرويد - APK
```bash
flutter build apk --release

# الملف: build/app/outputs/flutter-apk/app-release.apk
# يمكنك تثبيته مباشرة على أي هاتف أندرويد
```

### 6.2 للأندرويد - App Bundle (للـ Play Store)
```bash
flutter build appbundle --release

# الملف: build/app/outputs/bundle/release/app-release.aab
# هذا الملف للرفع على Google Play
```

### 6.3 للآيفون
```bash
flutter build ios --release

# افتح Xcode
open ios/Runner.xcworkspace

# Product > Archive
# Distribute App > App Store Connect
```

---

## 🎯 قائمة التحقق (Checklist)

### قبل التشغيل الأول
- [ ] Flutter مثبت ومحدّث
- [ ] Android Studio مثبت
- [ ] حساب Supabase منشأ
- [ ] قاعدة البيانات مهيأة (schema.sql)
- [ ] المفاتيح محدّثة في app_constants.dart
- [ ] حساب Firebase منشأ
- [ ] google-services.json مضاف (Android)
- [ ] GoogleService-Info.plist مضاف (iOS)

### قبل النشر
- [ ] جميع الاختبارات ناجحة: `flutter test`
- [ ] لا أخطاء في الكود: `flutter analyze`
- [ ] أيقونة التطبيق جاهزة
- [ ] Splash Screen مهيأ
- [ ] سياسة الخصوصية مكتوبة
- [ ] screenshots جاهزة
- [ ] وصف التطبيق جاهز

### للنشر على Google Play
- [ ] حساب Google Play Console (25$ مرة واحدة)
- [ ] Keystore منشأ ومحفوظ
- [ ] key.properties مهيأ
- [ ] App Bundle مبني
- [ ] Data Safety Form مملوء
- [ ] تبرير الأذونات مكتوب

### للنشر على App Store
- [ ] حساب Apple Developer (99$/سنة)
- [ ] Certificates منشأة
- [ ] Provisioning Profile جاهز
- [ ] Archive مبني
- [ ] App Store Connect Listing مملوء

---

## 🐛 حل المشاكل الشائعة

### مشكلة 1: `flutter: command not found`
**الحل:**
```bash
# أضف Flutter إلى PATH
export PATH="$PATH:/path/to/flutter/bin"

# أو على Windows، أضف إلى Environment Variables
```

### مشكلة 2: `No devices found`
**الحل:**
```bash
# للأندرويد - فعّل USB Debugging
# للآيفون - افتح Xcode وثق بالجهاز

# أو استخدم emulator/simulator
flutter emulators --launch <emulator_name>
```

### مشكلة 3: `Supabase connection failed`
**الحل:**
```bash
# تأكد من صحة المفاتيح في app_constants.dart
# تأكد من اتصال الإنترنت
# تحقق من RLS policies في Supabase
```

### مشكلة 4: `Build failed`
**الحل:**
```bash
# نظّف المشروع
flutter clean
flutter pub get

# للأندرويد
cd android
./gradlew clean
cd ..

# للآيفون
cd ios
pod install
cd ..
```

### مشكلة 5: `App crashes on startup`
**الحل:**
```bash
# تحقق من logs
adb logcat  # للأندرويد
console.app  # للآيفون

# تأكد من:
# - google-services.json موجود
# - المفاتيح صحيحة
# - الأذونات مضافة في AndroidManifest.xml
```

---

## 📱 اختبار الميزات الرئيسية

### 1. Parser Test
```bash
# أضف رسالة SMS تجريبية
adb shell am broadcast -a android.provider.Telephony.SMS_RECEIVED \
  --es "sms_body" "Vodafone Cash: You received 500.00 EGP from 01012345678"
```

### 2. Notification Test
```bash
# أرسل إشعار تجريبي من Firebase Console
# Cloud Messaging > Send your first message
```

### 3. Sync Test
```dart
// في main.dart، أضف:
import 'package:fintrack/core/services/providers.dart';

// ثم في أي شاشة:
final transactions = ref.watch(transactionListProvider);
print('Transactions: ${transactions.length}');
```

---

## 🎓 مصادر التعلم

### Flutter
- 📚 Documentation: https://flutter.dev/docs
- 🎥 YouTube: https://youtube.com/flutterdev
- 💬 Community: https://flutter.dev/community

### Supabase
- 📚 Documentation: https://supabase.com/docs
- 🎥 YouTube: https://youtube.com/supabase
- 💬 Discord: https://discord.supabase.com

### Firebase
- 📚 Documentation: https://firebase.google.com/docs
- 🎥 YouTube: https://youtube.com/firebase
- 💬 Blog: https://firebase.blog

---

## 📞 الدعم الفني

إذا واجهت مشكلة:

1. **ابحث في Documentation**
   - Flutter: https://flutter.dev/docs
   - Supabase: https://supabase.com/docs

2. **ابحث في Issues**
   - GitHub Issues: https://github.com/yourusername/fintrack/issues

3. **اطرح سؤال**
   - Stack Overflow: https://stackoverflow.com/questions/tagged/flutter
   - GitHub Discussions

4. **تواصل مباشر**
   - Email: support@fintrack.app

---

## ✅ اختبار نهائي

قبل اعتبار المشروع جاهزاً:

```bash
# 1. تحقق من عدم وجود أخطاء
flutter analyze

# 2. شغّل كل الاختبارات
flutter test

# 3. اختبر على جهاز حقيقي
flutter run --release

# 4. اختبر كل الميزات:
#    - تسجيل الدخول ✅
#    - إضافة حساب ✅
#    - إضافة معاملة ✅
#    - عرض التقارير ✅
#    - المزامنة ✅
#    - الإشعارات ✅
```

---

**🎉 مبروك! تطبيقك جاهز الآن!**

استمتع بتطوير FinTrack! 🚀
