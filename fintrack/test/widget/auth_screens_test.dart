import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fintrack/features/auth/presentation/screens/login_screen.dart';
import 'package:fintrack/features/auth/presentation/screens/register_screen.dart';
import 'package:fintrack/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:fintrack/features/auth/presentation/screens/onboarding_screen.dart';

void main() {
  group('LoginScreen', () {
    testWidgets('should display email and password fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
    });

    testWidgets('should display login button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('should show validation error for empty email', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();

      expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
    });

    testWidgets('should show validation error for short password',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'البريد الإلكتروني'),
        'test@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'كلمة المرور'),
        '123',
      );
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();

      expect(find.text('كلمة المرور يجب أن تكون 6 أحرف على الأقل'), findsOneWidget);
    });

    testWidgets('should have forgot password link', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    });

    testWidgets('should have register link', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );

      expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    });
  });

  group('RegisterScreen', () {
    testWidgets('should display all form fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RegisterScreen(),
          ),
        ),
      );

      expect(find.byType(TextFormField), findsNWidgets(5));
      expect(find.text('الاسم الكامل'), findsOneWidget);
      expect(find.text('البريد الإلكتروني'), findsOneWidget);
      expect(find.text('رقم الهاتف (اختياري)'), findsOneWidget);
      expect(find.text('كلمة المرور'), findsOneWidget);
      expect(find.text('تأكيد كلمة المرور'), findsOneWidget);
    });

    testWidgets('should display privacy notice', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RegisterScreen(),
          ),
        ),
      );

      expect(
        find.text('بياناتك مشفرة ومحمية ولن تتم مشاركتها مع أي طرف ثالث'),
        findsOneWidget,
      );
    });
  });

  group('OnboardingScreen', () {
    testWidgets('should display skip button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: OnboardingScreen(),
          ),
        ),
      );

      expect(find.text('تخطي'), findsOneWidget);
    });

    testWidgets('should display next button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: OnboardingScreen(),
          ),
        ),
      );

      expect(find.text('التالي'), findsOneWidget);
    });

    testWidgets('should navigate to next page', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: OnboardingScreen(),
          ),
        ),
      );

      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();

      // Should show different content on next page
      expect(find.text('كل أموالك في مكان واحد'), findsOneWidget);
    });
  });

  group('RoleSelectionScreen', () {
    testWidgets('should display role options', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RoleSelectionScreen(),
          ),
        ),
      );

      expect(find.text('مستخدم عادي'), findsOneWidget);
      expect(find.text('مدير'), findsOneWidget);
      expect(find.text('ربط بمدير موجود'), findsOneWidget);
    });

    testWidgets('should display manager code input', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RoleSelectionScreen(),
          ),
        ),
      );

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('ربط'), findsOneWidget);
    });
  });
}
