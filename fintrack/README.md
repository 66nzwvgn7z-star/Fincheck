# 📱 FinTrack - تطبيق تتبع المعاملات المالية

<div align="center">

**تطبيق موبايل متكامل لتتبع وتسجيل المعاملات البنكية والمحافظ الإلكترونية في مصر**

[Flutter](https://flutter.dev) • [Supabase](https://supabase.com) • [Android](https://developer.android.com) • [iOS](https://developer.apple.com)

</div>

---

## 🎯 المميزات الرئيسية

### للمستخدم العادي
- ✅ تتبع تلقائي للمعاملات من الإشعارات والرسائل النصية
- ✅ دعم المحافظ المصرية: فودافون كاش، اتصالات كاش، إنستاباي، فوري
- ✅ دعم البنوك: CIB، البنك الأهلي، بنك مصر، QNB
- ✅ تصنيف ذكي للمعاملات
- ✅ تقارير ورسوم بيانية لمصروفاتك
- ✅ إدخال يدوي للمعاملات
- ✅ العمل بدون إنترنت (Offline First)

### للمدير
- 👥 عرض كل الأجهزة المرتبطة
- 💰 أرصدة مجمعة لكل الحسابات
- 📊 تقارير شاملة ومفصلة
- 🔐 إدارة المستخدمين والصلاحيات
- 🔗 كود ربط فريد للمشاركة

### نظام الصلاحيات
| الدور | الصلاحيات |
|-------|-----------|
| **Super Admin** | كل شيء |
| **Manager** | عرض كل الأجهزة + إدارة المستخدمين + تقارير |
| **Accountant** | عرض أجهزة معينة + تصدير |
| **User** | بياناته فقط |
| **Viewer** | قراءة فقط |

---

## 🏗️ البنية التقنية

```
Frontend:     Flutter 3.x (Dart)
Backend:      Supabase (PostgreSQL + Auth + Storage + Realtime)
State:        Riverpod
Local DB:     Drift (SQLite) / Hive
Navigation:   go_router
Charts:       fl_chart
Native:       Kotlin (Android) / Swift (iOS)
```

---

## 📂 هيكل المشروع

```
fintrack/
├── lib/
│   ├── main.dart                              # نقطة البداية
│   ├── app_router.dart                        # إعدادات التنقل
│   │
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_constants.dart             # الثوابت والمزودين
│   │   │   └── strings_ar.dart                # النصوص العربية
│   │   ├── theme/
│   │   │   └── app_theme.dart                 # الثيم (فاتح + غامق)
│   │   ├── utils/
│   │   │   └── formatters.dart                # تنسيق العملات والتواريخ
│   │   ├── errors/
│   │   │   └── exceptions.dart                # معالجة الأخطاء
│   │   ├── network/
│   │   │   └── supabase_client.dart           # اتصال Supabase
│   │   └── services/
│   │       └── role_permission_system.dart    # نظام الصلاحيات
│   │
│   ├── features/
│   │   ├── auth/                              # المصادقة
│   │   │   ├── data/
│   │   │   │   ├── models/user_model.dart
│   │   │   │   └── repositories/auth_repository.dart
│   │   │   └── presentation/
│   │   │       └── screens/
│   │   │           ├── onboarding_screen.dart
│   │   │           ├── login_screen.dart
│   │   │           ├── register_screen.dart
│   │   │           ├── role_selection_screen.dart
│   │   │           └── permission_request_screen.dart
│   │   │
│   │   ├── dashboard/                         # لوحة التحكم
│   │   │   ├── screens/
│   │   │   │   ├── home_screen.dart
│   │   │   │   └── manager_dashboard.dart
│   │   │   └── widgets/
│   │   │       ├── summary_cards.dart
│   │   │       ├── recent_transactions.dart
│   │   │       └── charts/spending_chart.dart
│   │   │
│   │   ├── transactions/                      # المعاملات
│   │   │   └── presentation/screens/
│   │   │       ├── transactions_list_screen.dart
│   │   │       └── transaction_screens.dart
│   │   │
│   │   ├── accounts/                          # الحسابات
│   │   │   └── presentation/screens/
│   │   │       └── accounts_screens.dart
│   │   │
│   │   ├── admin/                             # الإدارة
│   │   │   └── screens/admin_screens.dart
│   │   │
│   │   ├── reports/                           # التقارير
│   │   │   └── screens/reports_screen.dart
│   │   │
│   │   ├── settings/                          # الإعدادات
│   │   │   └── screens/settings_screen.dart
│   │   │
│   │   └── parser/                            # محرك التحليل
│   │       └── transaction_parser_engine.dart
│   │
│   └── services/
│       ├── notification_listener_service.dart # خدمة الإشعارات
│       └── background_sync_service.dart       # المزامنة والتشفير
│
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml                # الأذونات
│       └── kotlin/com/fintrack/
│           └── FinTrackNotificationListener.kt # خدمة native
│
├── database/
│   └── schema.sql                             # قاعدة البيانات
│
├── assets/                                    # الصور والخطوط
│   ├── images/
│   ├── icons/
│   └── fonts/
│
└── test/                                      # الاختبارات
```

---

## 🚀 البدء السريع

### المتطلبات
- Flutter 3.16+
- Dart 3.2+
- Android Studio / VS Code
- Supabase حساب (مجاني)

### خطوات الإعداد

```bash
# 1. استنساخ المشروع
cd fintrack

# 2. تثبيت الاعتماديات
flutter pub get

# 3. إعداد Supabase
# - أنشئ مشروع جديد على https://supabase.com
# - نفّذ database/schema.sql
# - انسخ URL و Anon Key

# 4. إعداد المتغيرات
# في lib/core/constants/app_constants.dart:
# غيّر supabaseUrl و supabaseAnonKey

# 5. تشغيل التطبيق
flutter run

# أو للأندرويد فقط
flutter run -d android

# أو للآيفون فقط
flutter run -d ios
```

---

## 🔐 الأذونات المطلوبة

### Android
| الإذن | السبب |
|-------|-------|
| `READ_SMS` | قراءة رسائل البنك |
| `RECEIVE_SMS` | استقبال رسائل جديدة |
| `NOTIFICATION_LISTENER` | قراءة إشعارات التطبيقات المالية |
| `POST_NOTIFICATIONS` | إرسال تنبيهات |
| `FOREGROUND_SERVICE` | خدمة الخلفية |
| `USE_BIOMETRIC` | البصمة / Face ID |

### iOS
> ⚠️ iOS لا يسمح بقراءة إشعارات التطبيقات الأخرى
> - الحل: إدخال يدوي + تصوير الإيصالات + OCR

---

## 📊 المحافظ والبنوك المدعومة

### المحافظ الإلكترونية
| المحفظة | Provider ID | Regex Parser |
|---------|-------------|-------------|
| فودافون كاش | `vodafone_cash` | ✅ |
| اتصالات كاش | `etisalat_cash` | ✅ |
| أورانج كاش | `orange_cash` | ⏳ |
| وي باي | `we_pay` | ⏳ |
| إنستاباي | `instapay` | ✅ |
| فوري | `fawry` | ✅ |

### البنوك
| البنك | Provider ID | Regex Parser |
|-------|-------------|-------------|
| CIB | `cib` | ✅ |
| البنك الأهلي | `nbe` | ✅ |
| بنك مصر | `banque_misr` | ⏳ |
| QNB | `qnb` | ⏳ |

---

## 🗄️ قاعدة البيانات

تم تصميم قاعدة البيانات باستخدام **PostgreSQL** مع:
- ✅ Row Level Security (RLS) لحماية البيانات
- ✅ Triggers تلقائية لتحديث الأرصدة
- ✅ Views للتقارير والإحصائيات
- ✅ Full-text search على المعاملات
- ✅ Audit logs لتتبع كل عملية

انظر `database/schema.sql` للتفاصيل الكاملة.

---

## 🛡️ الأمان

- 🔒 **تشفير AES-256** للبيانات الحساسة
- 🔑 **Flutter Secure Storage** للمفاتيح
- 👆 **Biometric Auth** (بصمة + Face ID)
- 🚫 **Screenshot Protection** (أندرويد)
- 📱 **Root/Jailbreak Detection**
- 🔄 **TLS 1.3** لكل الاتصالات
- 🗝️ **Supabase RLS** لحماية البيانات على السيرفر

---

## 📱 لقطات الشاشة

```
┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│  Onboarding │  │    Login    │  │  Dashboard  │
│             │  │             │  │             │
│  📱 تتبع   │  │  📧 البريد  │  │  💰 الرصيد  │
│  تلقائي    │  │  🔒 المرور  │  │  📊 الرسوم  │
│             │  │             │  │  📋 المعاملات│
│  [ابدأ]    │  │  [دخول]    │  │             │
└─────────────┘  └─────────────┘  └─────────────┘

┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│ Role Select │  │Permissions  │  │   Manager   │
│             │  │             │  │             │
│  👤 مستخدم │  │ ✅ الإشعارات│  │ 👥 12 جهاز │
│  👔 مدير   │  │ ✅ الرسائل  │  │ 💰 250K    │
│  🔗 ربط    │  │ 📸 الكاميرا │  │ 📊 تقارير  │
│             │  │             │  │             │
└─────────────┘  └─────────────┘  └─────────────┘
```

---

## 📋 مراحل التطوير

### ✅ المرحلة 1: MVP
- [x] هيكل المشروع كامل
- [x] نظام المصادقة (تسجيل + دخول)
- [x] اختيار الدور (مستخدم / مدير)
- [x] طلب الأذونات
- [x] لوحة التحكم الرئيسية
- [x] شاشة المعاملات
- [x] إضافة معاملة يدوياً
- [x] إدارة الحسابات
- [x] Parser للمحافظ الرئيسية

### ⏳ المرحلة 2: الأتمتة
- [ ] خدمة قراءة الإشعارات (Native)
- [ ] خدمة قراءة الرسائل (Native)
- [ ] Parser لكل المحافظ
- [ ] مزامنة تلقائية
- [ ] كشف التكرار

### ⏳ المرحلة 3: لوحة المدير
- [ ] داشبورد المدير الكامل
- [ ] نظام الكودات
- [ ] إدارة المستخدمين
- [ ] تقارير مجمعة

### ⏳ المرحلة 4: التحسينات
- [ ] OCR لمسح الإيصالات
- [ ] إشعارات ذكية
- [ ] وضع ليلي
- [ ] تصدير Excel/PDF
- [ ] دعم iOS Shortcuts

---

## 🧪 الاختبارات

```bash
# اختبارات الوحدة
flutter test test/unit/

# اختبارات الواجهات
flutter test test/widget/

# اختبارات التكامل
flutter test integration_test/

# تحليل الكود
flutter analyze
```

---

## 📝 ملاحظات مهمة

### Google Play Store
- يجب تبرير أذونات SMS و Notification Listener
- تقديم فيديو يوضح استخدام الأذونات
- ملء Data Safety Form

### Apple App Store
- لا يمكن قراءة الإشعارات/الرسائل
- الحل: إدخال يدوي + OCR + Shortcuts
- مراجعة سياسة الخصوصية بعناية

---

## 📄 الترخيص

جميع الحقوق محفوظة © 2024 FinTrack

---

## 🤝 المساهمة

1. Fork المشروع
2. أنشئ فرع جديد (`git checkout -b feature/amazing-feature`)
3. Commit التغييرات (`git commit -m 'Add amazing feature'`)
4. Push للفرع (`git push origin feature/amazing-feature`)
5. افتح Pull Request

---

## 📧 التواصل

- 📧 Email: support@fintrack.app
- 🌐 Website: https://fintrack.app
- 🐦 Twitter: @fintrack_app

---

<div align="center">

**صُنع بـ ❤️ في مصر**

</div>
