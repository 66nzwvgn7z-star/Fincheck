/// FinTrack - Notification Listener Service
/// خدمة قراءة الإشعارات لتتبع المعاملات المالية تلقائياً
/// تعمل كـ Foreground Service لضمان الاستمرارية

import 'dart:async';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================
// Notification Data Model
// ============================================

class AppNotification {
  final String packageName;
  final String appName;
  final String title;
  final String body;
  final DateTime timestamp;
  final String? groupId;
  final Map<String, dynamic> extras;

  AppNotification({
    required this.packageName,
    required this.appName,
    required this.title,
    required this.body,
    required this.timestamp,
    this.groupId,
    this.extras = const {},
  });

  String get fullMessage => '$title $body'.trim();

  @override
  String toString() =>
      'AppNotification($appName: $title - $body)';
}

// ============================================
// Known Financial Apps
// ============================================

class FinancialApps {
  static const Map<String, String> androidPackages = {
    // المحافظ الإلكترونية
    'com.vodafone.cash': 'فودافون كاش',
    'com.etisalat.cash': 'اتصالات كاش',
    'com.orange.cash': 'أورانج كاش',
    'com.we.pay': 'وي باي',
    'com.instapay': 'إنستاباي',
    'com.fawry.myfawry': 'فوري',

    // البنوك
    'com.cib.mobile': 'CIB - التجاري الدولي',
    'com.nbe.mobile': 'البنك الأهلي المصري',
    'com.banquemisr.mobile': 'بنك مصر',
    'com.qnb.africa': 'QNB الأهلي',
    'com.alexbank.mobile': 'بنك الإسكندرية',
    'com.aaib.mobile': 'البنك العربي الأفريقي',
    'com.saib.mobile': 'بنك_saib',
    'com.hdbank.mobile': 'HD بنك',
    'com.blombank.mobile': 'بنك بلوم',

    // تطبيقات أخرى
    'com.paymob.wallet': 'Paymob',
    'com.accept.payments': 'Accept',
  };

  static bool isFinancialApp(String packageName) {
    return androidPackages.containsKey(packageName);
  }

  static String? getAppName(String packageName) {
    return androidPackages[packageName];
  }
}

// ============================================
// Notification Listener Service
// ============================================

/// خدمة قراءة الإشعارات
/// 
/// على Android: تستخدم NotificationListenerService API
/// على iOS: غير متاحة (يتم الاعتماد على الإدخال اليدوي)
class NotificationListenerService {
  static final NotificationListenerService _instance =
      NotificationListenerService._internal();
  factory NotificationListenerService() => _instance;
  NotificationListenerService._internal();

  final _controller = StreamController<AppNotification>.broadcast();
  final _processedIds = <String>{};
  bool _isRunning = false;

  /// Stream of financial notifications
  Stream<AppNotification> get notifications => _controller.stream;

  /// Check if the service is running
  bool get isRunning => _isRunning;

  /// Start listening for notifications
  Future<void> start() async {
    if (_isRunning) return;

    debugPrint('[NotificationService] Starting notification listener...');

    // Check if notification listener permission is granted
    final hasPermission = await _checkPermission();
    if (!hasPermission) {
      debugPrint(
          '[NotificationService] Permission not granted. Requesting...');
      throw NotificationPermissionException(
        'Notification listener permission not granted. '
        'Please enable it in Settings > Notifications > FinTrack',
      );
    }

    _isRunning = true;
    _startListening();
    debugPrint('[NotificationService] Started successfully');
  }

  /// Stop listening
  Future<void> stop() async {
    _isRunning = false;
    debugPrint('[NotificationService] Stopped');
  }

  /// Check if notification listener permission is granted
  Future<bool> _checkPermission() async {
    // Platform-specific implementation
    // Android: Check if NotificationListenerService is enabled
    // This requires platform channel implementation
    // 
    // Example platform channel:
    // final result = await _platform.invokeMethod('isNotificationListenerEnabled');
    // return result as bool;
    
    // Placeholder - actual implementation via MethodChannel
    return true;
  }

  /// Request notification listener permission
  Future<void> requestPermission() async {
    // Opens system settings for notification listener
    // Android: Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS
    
    // Platform channel call:
    // await _platform.invokeMethod('requestNotificationListenerPermission');
  }

  /// Start the actual listening process
  void _startListening() {
    // In production, this connects to the native NotificationListenerService
    // via platform channels and streams events back to Dart
    
    // The native Android service (Kotlin/Java) handles:
    // 1. onNotificationPosted() - new notification arrives
    // 2. Filter by financial app package names
    // 3. Send notification data to Flutter via EventChannel
  }

  /// Handle incoming notification
  void onNotificationReceived(Map<String, dynamic> data) {
    final notification = AppNotification(
      packageName: data['packageName'] ?? '',
      appName: data['appName'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        data['timestamp'] ?? DateTime.now().millisecondsSinceEpoch,
      ),
      extras: data['extras'] as Map<String, dynamic>? ?? {},
    );

    // Deduplication
    final messageId =
        '${notification.packageName}_${notification.body.hashCode}_${notification.timestamp.millisecondsSinceEpoch ~/ 5000}';
    if (_processedIds.contains(messageId)) {
      debugPrint('[NotificationService] Duplicate notification skipped');
      return;
    }
    _processedIds.add(messageId);

    // Clean up old IDs (keep last 1000)
    if (_processedIds.length > 1000) {
      _processedIds.clear();
    }

    // Only process financial app notifications
    if (FinancialApps.isFinancialApp(notification.packageName)) {
      debugPrint(
          '[NotificationService] Financial notification from: ${notification.appName}');
      _controller.add(notification);
    }
  }

  void dispose() {
    _controller.close();
  }
}

// ============================================
// SMS Listener Service
// ============================================

class SMSListenerService {
  static final SMSListenerService _instance = SMSListenerService._internal();
  factory SMSListenerService() => _instance;
  SMSListenerService._internal();

  final _controller = StreamController<SMSMessage>.broadcast();
  bool _isRunning = false;

  Stream<SMSMessage> get messages => _controller.stream;
  bool get isRunning => _isRunning;

  /// Known financial SMS senders
  static const List<String> knownSenders = [
    'Vodafone Cash',
    'Etisalat Cash',
    'Orange Cash',
    'WE Pay',
    'InstaPay',
    'Fawry',
    'CIB',
    'NBE',
    'Banque Misr',
    'QNB',
    'AlexBank',
    'AAIB',
  ];

  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;

    // Using telephony package for SMS listening
    // Telephony.instance.listenIncomingSms(
    //   onNewMessage: (SmsMessage message) {
    //     _onSMSReceived(message);
    //   },
    //   listenInBackground: true,
    // );

    debugPrint('[SMSListener] Started listening for SMS');
  }

  Future<void> stop() async {
    _isRunning = false;
    debugPrint('[SMSListener] Stopped');
  }

  void _onSMSReceived(SMSMessage message) {
    // Check if it's from a known financial sender
    final isFinancial = knownSenders.any((sender) =>
        message.sender?.contains(sender) == true ||
        message.body?.contains(sender) == true);

    if (isFinancial) {
      _controller.add(message);
    }
  }

  void dispose() {
    _controller.close();
  }
}

class SMSMessage {
  final String? sender;
  final String? body;
  final DateTime timestamp;

  SMSMessage({this.sender, this.body, DateTime? timestamp})
      : timestamp = timestamp ?? DateTime.now();
}

// ============================================
// Riverpod Providers
// ============================================

final notificationServiceProvider =
    Provider<NotificationListenerService>((ref) {
  return NotificationListenerService();
});

final smsServiceProvider = Provider<SMSListenerService>((ref) {
  return SMSListenerService();
});

final financialNotificationsProvider =
    StreamProvider<AppNotification>((ref) {
  final service = ref.watch(notificationServiceProvider);
  return service.notifications;
});

final financialSMSProvider = StreamProvider<SMSMessage>((ref) {
  final service = ref.watch(smsServiceProvider);
  return service.messages;
});

// ============================================
// Exceptions
// ============================================

class NotificationPermissionException implements Exception {
  final String message;
  NotificationPermissionException(this.message);

  @override
  String toString() => 'NotificationPermissionException: $message';
}
