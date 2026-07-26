// FinTrack - App Router
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/role_selection_screen.dart';
import 'features/auth/presentation/screens/onboarding_screen.dart';
import 'features/auth/presentation/screens/permission_request_screen.dart';
import 'features/dashboard/screens/home_screen.dart';
import 'features/dashboard/screens/manager_dashboard.dart';
import 'features/transactions/presentation/screens/transactions_list_screen.dart';
import 'features/transactions/presentation/screens/transaction_detail_screen.dart';
import 'features/transactions/presentation/screens/add_transaction_screen.dart';
import 'features/accounts/presentation/screens/accounts_screen.dart';
import 'features/accounts/presentation/screens/add_account_screen.dart';
import 'features/admin/screens/admin_dashboard.dart';
import 'features/admin/screens/user_management.dart';
import 'features/admin/screens/device_management.dart';
import 'features/admin/screens/permissions_screen.dart';
import 'features/reports/screens/reports_screen.dart';
import 'features/settings/screens/settings_screen.dart';
import 'features/assistant/screens/chat_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',
    redirect: (context, state) async {
      final session = Supabase.instance.client.auth.currentSession;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register' ||
          state.matchedLocation == '/onboarding';

      if (session == null && !isAuthRoute) {
        return '/onboarding';
      }

      if (session != null && isAuthRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      // Auth Routes
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/role-selection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/permissions',
        builder: (context, state) => const PermissionRequestScreen(),
      ),

      // Main Routes (with bottom nav)
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionsListScreen(),
      ),
      GoRoute(
        path: '/transaction/:id',
        builder: (context, state) => TransactionDetailScreen(
          id: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/add-transaction',
        builder: (context, state) => const AddTransactionScreen(),
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) => const AccountsScreen(),
      ),
      GoRoute(
        path: '/add-account',
        builder: (context, state) => const AddAccountScreen(),
      ),

      // Manager Routes
      GoRoute(
        path: '/manager',
        builder: (context, state) => const ManagerDashboard(),
      ),

      // Admin Routes
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboard(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const UserManagementScreen(),
      ),
      GoRoute(
        path: '/admin/devices',
        builder: (context, state) => const DeviceManagementScreen(),
      ),
      GoRoute(
        path: '/admin/permissions',
        builder: (context, state) => const PermissionsScreen(),
      ),

      // Reports
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),

      // Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),

      // AI Assistant
      GoRoute(
        path: '/assistant',
        builder: (context, state) => const ChatScreen(),
      ),
    ],
  );
});
