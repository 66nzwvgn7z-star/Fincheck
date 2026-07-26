// FinTrack - Supabase Client & Services
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supabase client provider
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Current session provider
final currentSessionProvider = StreamProvider<Session?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange.map((state) => state.session);
});

/// Current user ID provider
final currentUserIdProvider = Provider<String?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client.auth.currentUser?.id;
});

// ============================================
// Supabase Table References
// ============================================

class SupabaseTables {
  static const String profiles = 'profiles';
  static const String devices = 'devices';
  static const String accounts = 'accounts';
  static const String transactions = 'transactions';
  static const String categories = 'categories';
  static const String parserRules = 'parser_rules';
  static const String managerDeviceAccess = 'manager_device_access';
  static const String auditLogs = 'audit_logs';
}

// ============================================
// Base Repository
// ============================================

abstract class BaseRepository {
  final SupabaseClient client;

  BaseRepository(this.client);

  /// Log action to audit_logs
  Future<void> logAudit({
    required String action,
    String? resourceType,
    String? resourceId,
    Map<String, dynamic>? details,
  }) async {
    await client.from(SupabaseTables.auditLogs).insert({
      'user_id': client.auth.currentUser?.id,
      'action': action,
      'resource_type': resourceType,
      'resource_id': resourceId,
      'details': details,
    });
  }
}

// ============================================
// Realtime Subscriptions
// ============================================

class RealtimeService {
  final SupabaseClient _client;

  RealtimeService(this._client);

  /// Subscribe to new transactions
  Stream<List<Map<String, dynamic>>> subscribeToTransactions(String userId) {
    return _client
        .from(SupabaseTables.transactions)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('transaction_date', ascending: false);
  }

  /// Subscribe to account balance changes
  Stream<List<Map<String, dynamic>>> subscribeToAccounts(String userId) {
    return _client
        .from(SupabaseTables.accounts)
        .stream(primaryKey: ['id'])
        .eq('user_id', userId);
  }
}

final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return RealtimeService(client);
});
