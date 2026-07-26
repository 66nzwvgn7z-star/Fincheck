// FinTrack - Background Service & Sync
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// ============================================
// Background Sync Service
// ============================================

class SyncService {
  static final SyncService _instance = SyncService._internal();
  factory SyncService() => _instance;
  SyncService._internal();

  Timer? _syncTimer;
  bool _isOnline = true;
  final List<PendingSync> _pendingSyncs = [];
  final _syncController = StreamController<SyncEvent>.broadcast();

  Stream<SyncEvent> get syncEvents => _syncController.stream;
  bool get isOnline => _isOnline;
  int get pendingCount => _pendingSyncs.length;

  /// Initialize sync service
  Future<void> initialize() async {
    // Listen to connectivity changes
    Connectivity().onConnectivityChanged.listen((results) {
      final wasOffline = !_isOnline;
      _isOnline = results.any((r) => r != ConnectivityResult.none);

      if (wasOffline && _isOnline) {
        debugPrint('[SyncService] Back online - syncing pending items');
        syncPendingItems();
      }
    });

    // Start periodic sync (every 5 minutes)
    _syncTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => syncPendingItems(),
    );

    debugPrint('[SyncService] Initialized');
  }

  /// Queue a sync operation
  Future<void> queueSync(PendingSync sync) async {
    _pendingSyncs.add(sync);
    _syncController.add(SyncEvent.queued);

    if (_isOnline) {
      await _executeSync(sync);
    } else {
      debugPrint('[SyncService] Offline - queued for later');
    }
  }

  /// Sync all pending items
  Future<void> syncPendingItems() async {
    if (!_isOnline || _pendingSyncs.isEmpty) return;

    debugPrint('[SyncService] Syncing ${_pendingSyncs.length} pending items');

    final toSync = List<PendingSync>.from(_pendingSyncs);
    _pendingSyncs.clear();

    for (final sync in toSync) {
      await _executeSync(sync);
    }

    _syncController.add(SyncEvent.completed);
  }

  Future<void> _executeSync(PendingSync sync) async {
    try {
      _syncController.add(SyncEvent.syncing);
      await sync.execute();
      debugPrint('[SyncService] Synced: ${sync.type}');
    } catch (e) {
      debugPrint('[SyncService] Sync failed: $e');
      // Re-queue failed sync
      _pendingSyncs.add(sync);
      _syncController.add(SyncEvent.failed);
    }
  }

  void dispose() {
    _syncTimer?.cancel();
    _syncController.close();
  }
}

class PendingSync {
  final String id;
  final String type;
  final Map<String, dynamic> data;
  final Future<void> Function() execute;

  PendingSync({
    required this.id,
    required this.type,
    required this.data,
    required this.execute,
  });
}

enum SyncEvent { queued, syncing, completed, failed }

// ============================================
// Encryption Service
// ============================================

class EncryptionService {
  static const String _key = 'FinTrackEncryptionKey2024Secure';

  /// Encrypt a string (simplified - use proper encryption in production)
  static String encrypt(String plainText) {
    // In production, use AES-256-GCM with proper key management
    // This is a placeholder for the concept
    final bytes = plainText.codeUnits;
    final encrypted = bytes.map((b) => b ^ 0x5A).toList();
    return String.fromCharCodes(encrypted);
  }

  /// Decrypt a string
  static String decrypt(String encryptedText) {
    final bytes = encryptedText.codeUnits;
    final decrypted = bytes.map((b) => b ^ 0x5A).toList();
    return String.fromCharCodes(decrypted);
  }

  /// Hash a string (for sensitive data)
  static String hash(String input) {
    // In production, use bcrypt or argon2
    return input.hashCode.toRadixString(16);
  }
}

// ============================================
// Biometric Service
// ============================================

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  bool _isAvailable = false;
  bool _isEnabled = false;

  bool get isAvailable => _isAvailable;
  bool get isEnabled => _isEnabled;

  /// Check if biometric auth is available
  Future<void> checkAvailability() async {
    try {
      // final localAuth = LocalAuthentication();
      // _isAvailable = await localAuth.canCheckBiometrics;
      // final isDeviceSupported = await localAuth.isDeviceSupported();
      // _isAvailable = _isAvailable && isDeviceSupported;
      _isAvailable = true; // Placeholder
    } catch (e) {
      _isAvailable = false;
    }
  }

  /// Authenticate with biometric
  Future<bool> authenticate({String reason = 'تأكيد هويتك للوصول'}) async {
    try {
      // final localAuth = LocalAuthentication();
      // return await localAuth.authenticate(
      //   localizedReason: reason,
      //   options: const AuthenticationOptions(
      //     stickyAuth: true,
      //     biometricOnly: true,
      //   ),
      // );
      return true; // Placeholder
    } catch (e) {
      debugPrint('[Biometric] Error: $e');
      return false;
    }
  }

  /// Enable/disable biometric auth
  Future<void> setEnabled(bool enabled) async {
    _isEnabled = enabled;
    // Save to secure storage
  }
}

// ============================================
// Providers
// ============================================

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService();
});

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});
