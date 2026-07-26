# دليل الإعداد الكامل - FinTrack Setup Guide

## 📋 المتطلبات الأساسية

### 1. أدوات التطوير
```bash
# Flutter SDK (3.16+)
# تأكد من تثبيت Flutter
flutter doctor

# يجب أن تظهر كل العلامات خضراء
# ✅ Flutter
# ✅ Android toolchain
# ✅ iOS toolchain (Mac فقط)
# ✅ Android Studio
# ✅ VS Code
```

### 2. حسابات مطلوبة
- [Supabase](https://supabase.com) - Backend مجاني
- [Firebase](https://console.firebase.google.com) - Push Notifications
- [Google Play Console](https://play.google.com/console) - نشر أندرويد (25$ مرة واحدة)
- [Apple Developer](https://developer.apple.com) - نشر iOS (99$/سنة)

---

## 🚀 خطوات الإعداد التفصيلية

### الخطوة 1: إعداد Supabase

#### 1.1 إنشاء مشروع Supabase
1. اذهب إلى [supabase.com](https://supabase.com)
2. أنشئ حساب جديد أو سجل دخول
3. اضغط "New Project"
4. املأ البيانات:
   - **Name**: FinTrack
   - **Database Password**: (احفظه في مكان آمن)
   - **Region**: West EU (الأقرب لمصر)
   - **Pricing Plan**: Free

#### 1.2 إنشاء قاعدة البيانات
1. في لوحة Supabase، اذهب إلى **SQL Editor**
2. انسخ محتوى `database/schema.sql`
3. اضغط **Run** لتنفيذ الـ migrations
4. تأكد من إنشاء كل الجداول بنجاح

#### 1.3 تفعيل Row Level Security
```sql
-- تأكد من أن RLS مفعّل على كل الجداول
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public';
```

#### 1.4 الحصول على مفاتيح API
1. اذهب إلى **Settings** > **API**
2. انسخ:
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon public key**: `eyJhbGc...`

#### 1.5 تحديث الكود
افتح `lib/core/constants/app_constants.dart` وحدّث:
```dart
static const String supabaseUrl = 'https://your-project.supabase.co';
static const String supabaseAnonKey = 'your-anon-key';
```

---

### الخطوة 2: إعداد Firebase

#### 2.1 إنشاء مشروع Firebase
1. اذهب إلى [console.firebase.google.com](https://console.firebase.google.com)
2. اضغط "Add project"
3. املأ البيانات:
   - **Project name**: FinTrack
   - **Google Analytics**: فعّل
   - **Analytics account**: اختر أو أنشئ

#### 2.2 إضافة تطبيق Android
1. اضغط على أيقونة Android
2. املأ:
   - **Package name**: `com.fintrack.app`
   - **App nickname**: FinTrack
   - **SHA-1**: (احصل عليه من Android Studio)
3. حمّل `google-services.json`
4. ضعه في `android/app/google-services.json`

#### 2.3 إضافة تطبيق iOS
1. اضغط على أيقونة iOS
2. املأ:
   - **Bundle ID**: `com.fintrack.app`
   - **App nickname**: FinTrack
3. حمّل `GoogleService-Info.plist`
4. ضعه في `ios/Runner/GoogleService-Info.plist`

#### 2.4 الحصول على Server Key
1. اذهب إلى **Project Settings** > **Cloud Messaging**
2. انسخ **Server key** (للـ FCM)

---

### الخطوة 3: إعداد Android

#### 3.1 تحديث AndroidManifest.xml
تأكد من أن `android/app/src/main/AndroidManifest.xml` يحتوي على كل الأذونات المطلوبة.

#### 3.2 إنشاء keystore للإنتاج
```bash
# إنشاء keystore
keytool -genkey -v -keystore ~/fintrack-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias fintrack

# احفظ كلمة المرور في مكان آمن
```

#### 3.3 إعداد key.properties
أنشئ ملف `android/key.properties`:
```properties
storePassword=your_store_password
keyPassword=your_key_password
keyAlias=fintrack
storeFile=/path/to/fintrack-keystore.jks
```

#### 3.4 تحديث build.gradle
تأكد أن `android/app/build.gradle` يحتوي على:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

---

### الخطوة 4: إعداد iOS (Mac فقط)

#### 4.1 تحديث Info.plist
تأكد أن `ios/Runner/Info.plist` يحتوي على كل أوصاف الخصوصية.

#### 4.2 تثبيت CocoaPods
```bash
cd ios
pod install
cd ..
```

#### 4.3 إعداد Signing
1. افتح `ios/Runner.xcworkspace` في Xcode
2. اختر **Runner** > **Signing & Capabilities**
3. فعّل **Automatically manage signing**
4. اختر Team الخاص بك

---

### الخطوة 5: تشغيل التطبيق

#### 5.1 تثبيت الاعتماديات
```bash
flutter pub get
```

#### 5.2 تشغيل على Android
```bash
# تشغيل على emulator
flutter emulators --launch pixel_4

# تشغيل التطبيق
flutter run

# أو على جهاز حقيقي
flutter devices
flutter run -d <device_id>
```

#### 5.3 تشغيل على iOS
```bash
# فتح Simulator
open -a Simulator

# تشغيل التطبيق
flutter run

# أو على جهاز حقيقي
flutter run -d <device_id>
```

---

### الخطوة 6: النشر

#### 6.1 بناء APK (Android)
```bash
flutter build apk --release
```
الملف: `build/app/outputs/flutter-apk/app-release.apk`

#### 6.2 بناء App Bundle (Android)
```bash
flutter build appbundle --release
```
الملف: `build/app/outputs/bundle/release/app-release.aab`

#### 6.3 بناء iOS
```bash
flutter build ios --release
```

#### 6.4 النشر على Google Play
1. اذهب إلى [Play Console](https://play.google.com/console)
2. أنشئ تطبيق جديد
3. املأ البيانات:
   - **App name**: FinTrack
   - **Default language**: Arabic
   - **App category**: Finance
4. ارفع `app-release.aab`
5. املأ Data Safety Form
6. قدّم للمراجعة

#### 6.5 النشر على App Store
1. افتح Xcode
2. **Product** > **Archive**
3. **Distribute App** > **App Store Connect**
4. اذهب إلى [App Store Connect](https://appstoreconnect.apple.com)
5. أكمل البيانات
6. قدّم للمراجعة

---

## 🔧 إعدادات إضافية

### إعداد Fastlane (أتمتة النشر)
```bash
# تثبيت Fastlane
gem install fastlane

# إعداد Android
cd android
fastlane init

# إعداد iOS
cd ios
fastlane init
```

### إعداد CI/CD
1. اذهب إلى GitHub repository
2. **Settings** > **Secrets and variables** > **Actions**
3. أضف Secrets:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   - `ANDROID_KEYSTORE_BASE64`
   - `ANDROID_KEYSTORE_PASSWORD`
   - `ANDROID_KEY_PASSWORD`
   - `PLAY_STORE_SERVICE_ACCOUNT`
   - `APP_STORE_KEY_ID`
   - `APP_STORE_ISSUER_ID`
   - `APP_STORE_PRIVATE_KEY`

---

## 📝 Google Play - تبرير الأذونات

### عند رفع التطبيق، ستحتاج لتبرير:

#### 1. READ_SMS
**الاستخدام**: قراءة رسائل المعاملات من البنوك والمحافظ الإلكترونية لتسجيلها تلقائياً في التطبيق.

**لماذا مطلوب**: التطبيق يحتاج لقراءة رسائل SMS من البنوك (CIB, NBE, etc.) والمحافظ (Vodafone Cash, InstaPay, etc.) لاستخراج بيانات المعاملات (المبلغ، النوع، الرصيد) وتسجيلها تلقائياً.

**البديل**: لا يوجد بديل - الإدخال اليدوي غير عملي للمستخدمين الذين لديهم مئات المعاملات شهرياً.

#### 2. Notification Listener
**الاستخدام**: قراءة إشعارات التطبيقات المالية (البنوك والمحافظ) لتتبع المعاملات.

**لماذا مطلوب**: بعض البنوك والمحافظ ترسل إشعارات بدلاً من SMS. التطبيق يحتاج لقراءة هذه الإشعارات لاستخراج بيانات المعاملات.

**البديل**: لا يوجد بديل - التطبيقات المالية لا توفر APIs عامة.

---

## 🧪 الاختبارات

### تشغيل كل الاختبارات
```bash
# Unit tests
flutter test test/unit/

# Widget tests
flutter test test/widget/

# Integration tests
flutter test integration_test/

# Coverage
flutter test --coverage
```

---

## 📊 المراقبة والتحليلات

### Supabase Dashboard
- **Logs**: مراقبة الأخطاء
- **Analytics**: إحصائيات الاستخدام
- **Database**: مراقبة الأداء

### Firebase Console
- **Crashlytics**: تتبع الأعطال
- **Analytics**: سلوك المستخدمين
- **Performance**: أداء التطبيق

---

## 🔄 التحديثات

### تحديث نسخة التطبيق
```bash
# تحديث في pubspec.yaml
version: 1.0.1+2

# بناء ونشر
flutter build appbundle --release
# ارفع على Play Console
```

### تحديث قاعدة البيانات
```sql
-- أضف migration جديد في Supabase SQL Editor
ALTER TABLE transactions ADD COLUMN notes TEXT;
```

---

## 🆘 حل المشاكل الشائعة

### مشكلة: التطبيق لا يقرأ الإشعارات
**الحل**: 
1. تأكد من تفعيل Notification Listener في الإعدادات
2. استبعد التطبيق من Battery Optimization
3. أعد تشغيل الجهاز

### مشكلة: الرسائل لا تظهر
**الحل**:
1. تأكد من إعطاء إذن SMS
2. تأكد من أن الرسائل من مرسلين معروفين
3. تحقق من Logs في Supabase

### مشكلة: المزامنة لا تعمل
**الحل**:
1. تحقق من اتصال الإنترنت
2. تحقق من مفاتيح Supabase
3. تحقق من RLS policies

---

## 📞 الدعم

- **Email**: support@fintrack.app
- **Website**: https://fintrack.app
- **GitHub Issues**: https://github.com/yourusername/fintrack/issues

---

## ✅ Checklist قبل النشر

- [ ] Supabase project created and configured
- [ ] Database schema applied
- [ ] Firebase project created
- [ ] google-services.json added (Android)
- [ ] GoogleService-Info.plist added (iOS)
- [ ] app_constants.dart updated with Supabase credentials
- [ ] All tests passing
- [ ] Privacy policy page created
- [ ] Terms of service page created
- [ ] App icons generated (all sizes)
- [ ] Splash screen configured
- [ ] ProGuard/R8 configured (Android)
- [ ] Keystore created and backed up
- [ ] Play Store listing prepared
- [ ] App Store listing prepared
- [ ] Screenshots prepared (all devices)
- [ ] Feature graphic prepared (Play Store)
- [ ] Data Safety form filled (Play Store)
- [ ] Permission justifications prepared
- [ ] CI/CD pipeline configured
- [ ] Monitoring setup (Crashlytics, Analytics)

---

**🎉 مبروك! تطبيقك جاهز للنشر!**
