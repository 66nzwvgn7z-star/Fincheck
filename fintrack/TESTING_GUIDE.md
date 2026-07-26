# 🧪 دليل الاختبار الشامل - Comprehensive Testing Guide

## 1️⃣ اختبارات الـ Parsers

### 1.1 اختبار فودافون كاش
```dart
// في test/unit/parser_test.dart
test('Vodafone Cash - Receive', () {
  const msg = 'Vodafone Cash: You received 500.00 EGP from 01012345678. Balance: 1250.00 EGP';
  final result = parser.parse(msg);
  
  expect(result.success, true);
  expect(result.transaction!.type, TransactionType.credit);
  expect(result.transaction!.amount, 500.00);
  expect(result.transaction!.balance, 1250.00);
  expect(result.transaction!.counterparty, '01012345678');
});

test('Vodafone Cash - Send', () {
  const msg = 'Vodafone Cash: You sent 300.00 EGP to 01087654321. Balance: 950.00 EGP';
  final result = parser.parse(msg);
  
  expect(result.success, true);
  expect(result.transaction!.type, TransactionType.debit);
  expect(result.transaction!.amount, 300.00);
});
```

### 1.2 اختبار CIB
```dart
test('CIB - Debit', () {
  const msg = 'CIB: Debit of 1500.00 EGP from your account ****1234. Balance: 8500.00 EGP';
  final result = parser.parse(msg);
  
  expect(result.success, true);
  expect(result.transaction!.type, TransactionType.debit);
  expect(result.transaction!.amount, 1500.00);
  expect(result.transaction!.accountNumber, '1234');
});
```

### 1.3 اختبار InstaPay
```dart
test('InstaPay - Transfer', () {
  const msg = 'InstaPay: Transfer of 750.00 EGP to Ahmed Mohamed. Reference: IP123456';
  final result = parser.parse(msg);
  
  expect(result.success, true);
  expect(result.transaction!.amount, 750.00);
  expect(result.transaction!.referenceNumber, 'IP123456');
});
```

---

## 2️⃣ اختبارات الشاشات (Widget Tests)

### 2.1 اختبار شاشة تسجيل الدخول
```dart
// في test/widget/auth_screens_test.dart
testWidgets('Login - Empty fields validation', (tester) async {
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: LoginScreen())));
  
  // اضغط على زر تسجيل الدخول بدون ملء الحقول
  await tester.tap(find.text('تسجيل الدخول'));
  await tester.pump();
  
  // يجب أن تظهر رسائل الخطأ
  expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
  expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
});

testWidgets('Login - Invalid email validation', (tester) async {
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: LoginScreen())));
  
  await tester.enterText(find.byType(TextFormField).first, 'invalid-email');
  await tester.tap(find.text('تسجيل الدخول'));
  await tester.pump();
  
  expect(find.text('البريد الإلكتروني غير صحيح'), findsOneWidget);
});
```

### 2.2 اختبار شاشة التسجيل
```dart
testWidgets('Register - Password mismatch', (tester) async {
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: RegisterScreen())));
  
  // املأ الحقول
  await tester.enterText(find.byType(TextFormField).at(0), 'أحمد محمد');
  await tester.enterText(find.byType(TextFormField).at(1), 'test@example.com');
  await tester.enterText(find.byType(TextFormField).at(3), 'password123');
  await tester.enterText(find.byType(TextFormField).at(4), 'password456');
  
  await tester.tap(find.text('إنشاء الحساب'));
  await tester.pump();
  
  expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
});
```

---

## 3️⃣ اختبارات التكامل (Integration Tests)

### 3.1 اختبار تدفق التسجيل الكامل
```dart
// في integration_test/app_test.dart
testWidgets('Complete registration flow', (tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  // Onboarding → تخطي
  await tester.tap(find.text('تخطي'));
  await tester.pumpAndSettle();
  
  // Login → إنشاء حساب
  await tester.tap(find.text('إنشاء حساب جديد'));
  await tester.pumpAndSettle();
  
  // املأ نموذج التسجيل
  await tester.enterText(find.byType(TextFormField).at(0), 'أحمد محمد');
  await tester.enterText(find.byType(TextFormField).at(1), 'test@example.com');
  await tester.enterText(find.byType(TextFormField).at(3), 'password123');
  await tester.enterText(find.byType(TextFormField).at(4), 'password123');
  
  await tester.tap(find.text('إنشاء الحساب'));
  await tester.pumpAndSettle(const Duration(seconds: 3));
  
  // يجب الانتقال إلى شاشة اختيار الدور
  expect(find.byType(RoleSelectionScreen), findsOneWidget);
});
```

### 3.2 اختبار إضافة معاملة
```dart
testWidgets('Add transaction flow', (tester) async {
  // افترض أن المستخدم مسجل دخول بالفعل
  
  // اضغط على زر إضافة معاملة
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
  
  // اختر نوع المعاملة
  await tester.tap(find.text('مصروف'));
  await tester.pump();
  
  // املأ البيانات
  await tester.enterText(find.widgetWithText(TextFormField, 'المبلغ'), '50');
  await tester.enterText(find.widgetWithText(TextFormField, 'الوصف'), 'غداء');
  
  // احفظ
  await tester.tap(find.text('حفظ المعاملة'));
  await tester.pumpAndSettle();
  
  // تحقق من ظهور المعاملة في القائمة
  expect(find.text('غداء'), findsOneWidget);
  expect(find.text('50.00 ج.م'), findsOneWidget);
});
```

---

## 4️⃣ اختبارات الأداء (Performance Tests)

### 4.1 اختبار سرعة التحميل
```dart
testWidgets('Dashboard loads within 2 seconds', (tester) async {
  final stopwatch = Stopwatch()..start();
  
  await tester.pumpWidget(ProviderScope(child: MaterialApp(home: HomeScreen())));
  await tester.pumpAndSettle();
  
  stopwatch.stop();
  
  expect(stopwatch.elapsedMilliseconds, lessThan(2000));
});
```

### 4.2 اختبار التمرير السلس
```dart
testWidgets('Smooth scrolling with 100 transactions', (tester) async {
  // أضف 100 معاملة للاختبار
  
  // مرر للأسفل
  await tester.fling(
    find.byType(ListView),
    const Offset(0, -500),
    1000,
  );
  await tester.pumpAndSettle();
  
  // يجب أن يكون التمرير سلساً بدون تقطيع
  expect(tester.takeException(), isNull);
});
```

---

## 5️⃣ اختبارات الأمان (Security Tests)

### 5.1 اختبار Row Level Security
```dart
test('User can only see own transactions', () async {
  // سجل دخول كمستخدم 1
  await supabase.auth.signInWithPassword(
    email: 'user1@test.com',
    password: 'password123',
  );
  
  // أضف معاملة
  await supabase.from('transactions').insert({
    'user_id': supabase.auth.currentUser!.id,
    'amount': 100,
    'type': 'debit',
  });
  
  // سجل دخول كمستخدم 2
  await supabase.auth.signInWithPassword(
    email: 'user2@test.com',
    password: 'password123',
  );
  
  // حاول جلب معاملات المستخدم 1
  final transactions = await supabase
      .from('transactions')
      .select()
      .eq('user_id', 'user1_id');
  
  // يجب أن تكون القائمة فارغة
  expect(transactions, isEmpty);
});
```

### 5.2 اختبار تشفير البيانات
```dart
test('Sensitive data is encrypted', () {
  const sensitiveData = '01012345678';
  final encrypted = EncryptionService.encrypt(sensitiveData);
  
  expect(encrypted, isNot(equals(sensitiveData)));
  
  final decrypted = EncryptionService.decrypt(encrypted);
  expect(decrypted, equals(sensitiveData));
});
```

---

## 6️⃣ اختبارات Native Features

### 6.1 اختبار Notification Listener (Android)
```bash
# أرسل إشعار تجريبي
adb shell am broadcast -a android.intent.action.NOTIFICATION_LISTENER \
  --es "package" "com.vodafone.cash" \
  --es "title" "Vodafone Cash" \
  --es "text" "You received 500.00 EGP from 01012345678"
```

### 6.2 اختبار SMS Receiver (Android)
```bash
# أرسل SMS تجريبي
adb shell am broadcast -a android.provider.Telephony.SMS_RECEIVED \
  --es "sms_body" "CIB: Debit of 1500.00 EGP from your account ****1234" \
  --es "sms_sender" "CIB"
```

---

## 7️⃣ اختبارات الـ Offline Mode

### 7.1 اختبار العمل بدون إنترنت
```dart
testWidgets('App works offline', (tester) async {
  // أوقف الإنترنت
  // (في الجهاز الحقيقي: فعّل وضع الطيران)
  
  // أضف معاملة
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
  
  await tester.enterText(find.widgetWithText(TextFormField, 'المبلغ'), '50');
  await tester.tap(find.text('حفظ المعاملة'));
  await tester.pumpAndSettle();
  
  // يجب أن تُحفظ محلياً
  expect(find.text('50.00 ج.م'), findsOneWidget);
  
  // أعد تشغيل الإنترنت
  // يجب أن تُزامن تلقائياً
});
```

---

## 8️⃣ اختبارات الـ Manager Features

### 8.1 اختبار ربط جهاز بالمدير
```dart
testWidgets('Link device to manager', (tester) async {
  // كمدير: احصل على كود المدير
  final managerCode = 'MGR-ABC123';
  
  // كمستخدم: أدخل الكود
  await tester.enterText(find.byType(TextFormField), managerCode);
  await tester.tap(find.text('ربط'));
  await tester.pumpAndSettle();
  
  // يجب أن يظهر رسالة نجاح
  expect(find.text('تم الربط بنجاح'), findsOneWidget);
  
  // كمدير: تحقق من ظهور الجهاز
  // (سجل دخول كمدير وتحقق من Dashboard)
});
```

### 8.2 اختبار صلاحيات المدير
```dart
test('Manager can view linked devices', () async {
  // سجل دخول كمدير
  await supabase.auth.signInWithPassword(
    email: 'manager@test.com',
    password: 'password123',
  );
  
  // جلب الأجهزة المرتبطة
  final devices = await supabase
      .from('manager_device_access')
      .select('device_id, user_id')
      .eq('manager_id', supabase.auth.currentUser!.id);
  
  expect(devices, isNotEmpty);
});

test('Regular user cannot access admin panel', () async {
  // سجل دخول كمستخدم عادي
  await supabase.auth.signInWithPassword(
    email: 'user@test.com',
    password: 'password123',
  );
  
  // حاول الوصول للوحة الإدارة
  try {
    await supabase
        .from('profiles')
        .select()
        .eq('role', 'manager');
    
    fail('Should throw permission error');
  } catch (e) {
    expect(e.toString(), contains('permission'));
  }
});
```

---

## 9️⃣ اختبارات التصدير

### 9.1 اختبار تصدير Excel
```dart
test('Export transactions to Excel', () async {
  final transactions = [
    // ... بيانات تجريبية
  ];
  
  final filePath = await ExcelExportService.exportTransactions(transactions);
  
  expect(File(filePath).existsSync(), true);
  expect(filePath.endsWith('.xlsx'), true);
});
```

### 9.2 اختبار تصدير PDF
```dart
test('Export transactions to PDF', () async {
  final transactions = [
    // ... بيانات تجريبية
  ];
  
  final filePath = await PDFExportService.exportTransactionsPDF(transactions);
  
  expect(File(filePath).existsSync(), true);
  expect(filePath.endsWith('.pdf'), true);
});
```

---

## 🔟 اختبارات الـ Reports

### 10.1 اختبار حساب الإحصائيات
```dart
test('Monthly summary calculation', () async {
  final db = AppDatabase();
  
  // أضف معاملات تجريبية
  await db.insertTransaction(LocalTransactionsCompanion.insert(
    id: 'test1',
    userId: 'user1',
    type: 'credit',
    amount: 1000,
    source: 'manual',
    transactionDate: DateTime.now(),
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  ));
  
  await db.insertTransaction(LocalTransactionsCompanion.insert(
    id: 'test2',
    userId: 'user1',
    type: 'debit',
    amount: 300,
    source: 'manual',
    transactionDate: DateTime.now(),
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  ));
  
  final summary = await db.getMonthlySummary('user1', DateTime.now());
  
  expect(summary['credits'], 1000);
  expect(summary['debits'], 300);
  expect(summary['net'], 700);
});
```

---

## 📋 Checklist الاختبار النهائي

قبل اعتبار التطبيق جاهزاً للنشر:

### Parsers
- [ ] فودافون كاش - Receive
- [ ] فودافون كاش - Send
- [ ] اتصالات كاش - Receive/Send
- [ ] أورانج كاش - Receive/Send
- [ ] وي باي - Receive/Send
- [ ] إنستاباي - Transfer
- [ ] فوري - Payment
- [ ] CIB - Debit/Credit
- [ ] البنك الأهلي - Debit/Credit
- [ ] بنك مصر - Debit/Credit
- [ ] QNB - Debit/Credit
- [ ] بنك الإسكندرية - Debit/Credit
- [ ] البنك العربي الأفريقي - Debit/Credit

### Screens
- [ ] Onboarding - Navigation
- [ ] Login - Validation
- [ ] Login - Success
- [ ] Login - Error handling
- [ ] Register - Validation
- [ ] Register - Success
- [ ] Role Selection - User
- [ ] Role Selection - Manager
- [ ] Role Selection - Link to Manager
- [ ] Permission Request - Grant
- [ ] Permission Request - Deny

### Features
- [ ] Add transaction - Manual
- [ ] Add transaction - From notification
- [ ] Add transaction - From SMS
- [ ] Edit transaction
- [ ] Delete transaction
- [ ] Add account
- [ ] Edit account
- [ ] Delete account
- [ ] View transactions list
- [ ] Filter transactions
- [ ] Search transactions
- [ ] View reports
- [ ] Export to Excel
- [ ] Export to PDF

### Manager Features
- [ ] Generate manager code
- [ ] Link device to manager
- [ ] View linked devices
- [ ] View all transactions
- [ ] Export manager report

### Security
- [ ] RLS - User isolation
- [ ] RLS - Manager access
- [ ] Biometric authentication
- [ ] Data encryption
- [ ] Secure storage

### Performance
- [ ] App loads < 2 seconds
- [ ] Smooth scrolling
- [ ] No memory leaks
- [ ] Background sync works

### Offline Mode
- [ ] Add transaction offline
- [ ] Sync when online
- [ ] Conflict resolution

---

## 🧪 تشغيل جميع الاختبارات

```bash
# Unit tests
flutter test test/unit/

# Widget tests
flutter test test/widget/

# Integration tests
flutter test integration_test/

# All tests with coverage
flutter test --coverage

# عرض تقرير التغطية
# افتح: coverage/lcov-report/index.html
```

---

## 📊 معايير النجاح

- ✅ **Parsers**: 100% success rate على الرسائل الحقيقية
- ✅ **Widget Tests**: > 80% coverage
- ✅ **Integration Tests**: جميع التدفقات الرئيسية ناجحة
- ✅ **Performance**: < 2 ثانية تحميل، 60 FPS
- ✅ **Security**: لا تسريب بيانات، RLS يعمل
- ✅ **Offline**: يعمل بدون إنترنت، مزامنة صحيحة

---

**المشروع جاهز للاختبار الشامل! 🎯**
