import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fintrack/main.dart';
import 'package:fintrack/features/auth/presentation/screens/login_screen.dart';
import 'package:fintrack/features/auth/presentation/screens/register_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Flow', () {
    testWidgets('should navigate from onboarding to login', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: FinTrackApp()));
      await tester.pumpAndSettle();

      // Should show onboarding
      expect(find.text('تخطي'), findsOneWidget);

      // Tap skip
      await tester.tap(find.text('تخطي'));
      await tester.pumpAndSettle();

      // Should navigate to login
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('should navigate from onboarding to register', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: FinTrackApp()));
      await tester.pumpAndSettle();

      // Navigate through onboarding pages
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التالي'));
      await tester.pumpAndSettle();

      // Should show "ابدأ الآن" button on last page
      expect(find.text('ابدأ الآن'), findsOneWidget);

      // Tap to go to register
      await tester.tap(find.text('ابدأ الآن'));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterScreen), findsOneWidget);
    });

    testWidgets('should validate login form', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: FinTrackApp()));
      await tester.pumpAndSettle();

      // Go to login
      await tester.tap(find.text('تخطي'));
      await tester.pumpAndSettle();

      // Try to login with empty fields
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pump();

      // Should show validation errors
      expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
      expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    });

    testWidgets('should validate register form', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: FinTrackApp()));
      await tester.pumpAndSettle();

      // Go to register
      await tester.tap(find.text('تخطي'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إنشاء حساب جديد'));
      await tester.pumpAndSettle();

      // Try to register with empty fields
      await tester.tap(find.text('إنشاء الحساب'));
      await tester.pump();

      // Should show validation errors
      expect(find.text('الاسم مطلوب'), findsOneWidget);
      expect(find.text('البريد الإلكتروني مطلوب'), findsOneWidget);
      expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
    });
  });

  group('Navigation Flow', () {
    testWidgets('should navigate between login and register', (tester) async {
      await tester.pumpWidget(const ProviderScope(child: FinTrackApp()));
      await tester.pumpAndSettle();

      // Go to login
      await tester.tap(find.text('تخطي'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      // Go to register
      await tester.tap(find.text('إنشاء حساب جديد'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);

      // Go back to login
      await tester.tap(find.text('تسجيل الدخول'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}
