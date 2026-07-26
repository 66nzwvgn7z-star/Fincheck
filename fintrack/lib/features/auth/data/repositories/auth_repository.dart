// FinTrack - Auth Repository
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/network/supabase_client.dart';
import '../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  /// Sign up with email and password
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String role = 'user',
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'phone': phone,
          'role': role,
        },
      );

      if (response.user == null) {
        throw const AuthException('فشل إنشاء الحساب');
      }

      return UserModel.fromSupabaseUser(response.user!);
    } on AuthApiException catch (e) {
      throw AuthException(_mapAuthError(e));
    } catch (e) {
      throw AuthException('حدث خطأ: $e');
    }
  }

  /// Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw const AuthException('فشل تسجيل الدخول');
      }

      return UserModel.fromSupabaseUser(response.user!);
    } on AuthApiException catch (e) {
      throw AuthException(_mapAuthError(e));
    } catch (e) {
      throw AuthException('حدث خطأ: $e');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Get current user profile
  Future<UserModel?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    try {
      final data = await _client
          .from(SupabaseTables.profiles)
          .select()
          .eq('id', user.id)
          .single();

      return UserModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Update user role
  Future<void> updateRole(String userId, String role) async {
    await _client
        .from(SupabaseTables.profiles)
        .update({'role': role})
        .eq('id', userId);
  }

  /// Set manager code for user
  Future<String> setManagerCode(String userId) async {
    final code = _generateManagerCode();
    await _client
        .from(SupabaseTables.profiles)
        .update({'manager_code': code, 'role': 'manager'})
        .eq('id', userId);
    return code;
  }

  /// Link user to manager
  Future<void> linkToManager(String userId, String managerCode) async {
    // Find manager by code
    final managerData = await _client
        .from(SupabaseTables.profiles)
        .select('id')
        .eq('manager_code', managerCode)
        .eq('role', 'manager')
        .maybeSingle();

    if (managerData == null) {
      throw const NotFoundException('كود المدير غير صحيح');
    }

    final managerId = managerData['id'] as String;

    // Update user to link to manager
    await _client
        .from(SupabaseTables.profiles)
        .update({'parent_manager_id': managerId})
        .eq('id', userId);

    // Create access record for all user's devices
    final devices = await _client
        .from(SupabaseTables.devices)
        .select('id')
        .eq('user_id', userId);

    for (final device in devices) {
      await _client
          .from(SupabaseTables.managerDeviceAccess)
          .upsert({
            'manager_id': managerId,
            'device_id': device['id'],
            'user_id': userId,
            'access_level': 'read',
          }, onConflict: 'manager_id,device_id');
    }
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  String _generateManagerCode() {
    final random = DateTime.now().millisecondsSinceEpoch;
    final code = random.toRadixString(36).toUpperCase().substring(0, 6);
    return 'MGR-$code';
  }

  String _mapAuthError(AuthApiException e) {
    switch (e.message) {
      case 'Invalid login credentials':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
      case 'Email not confirmed':
        return 'البريد الإلكتروني غير مؤكد';
      case 'User already registered':
        return 'البريد الإلكتروني مسجل مسبقاً';
      default:
        return 'خطأ: ${e.message}';
    }
  }
}
