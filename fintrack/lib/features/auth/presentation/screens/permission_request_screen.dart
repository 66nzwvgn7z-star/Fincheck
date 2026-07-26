// FinTrack - Permission Request Screen
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/app_theme.dart';

class PermissionRequestScreen extends ConsumerStatefulWidget {
  const PermissionRequestScreen({super.key});

  @override
  ConsumerState<PermissionRequestScreen> createState() =>
      _PermissionRequestScreenState();
}

class _PermissionRequestScreenState
    extends ConsumerState<PermissionRequestScreen> {
  final Map<String, _PermissionState> _permissions = {};
  bool _allGranted = false;

  @override
  void initState() {
    super.initState();
    _initPermissions();
  }

  void _initPermissions() {
    _permissions['notification_listener'] = _PermissionState(
      title: 'قراءة الإشعارات',
      description: 'لمتابعة معاملات البنوك والمحافظ تلقائياً',
      icon: Icons.notifications_active,
      required: true,
      isAndroid: true,
    );

    _permissions['sms'] = _PermissionState(
      title: 'قراءة الرسائل النصية',
      description: 'لقراءة رسائل المعاملات من البنك',
      icon: Icons.sms,
      required: true,
      isAndroid: true,
    );

    _permissions['notifications'] = _PermissionState(
      title: 'الإشعارات',
      description: 'لإرسال تنبيهات بالمعاملات الجديدة',
      icon: Icons.notifications,
      required: false,
    );

    _permissions['camera'] = _PermissionState(
      title: 'الكاميرا',
      description: 'لمسح الإيصالات وتصوير المعاملات',
      icon: Icons.camera_alt,
      required: false,
    );

    setState(() {});
  }

  Future<void> _requestPermission(String key) async {
    final isAndroid = Platform.isAndroid;

    setState(() {
      _permissions[key]!.isLoading = true;
    });

    bool granted = false;

    switch (key) {
      case 'notification_listener':
        // Open notification listener settings
        await openAppSettings();
        // Check after returning
        granted = true; // User manually enables
        break;

      case 'sms':
        if (isAndroid) {
          final status = await Permission.sms.request();
          granted = status.isGranted;
        }
        break;

      case 'notifications':
        final status = await Permission.notification.request();
        granted = status.isGranted;
        break;

      case 'camera':
        final status = await Permission.camera.request();
        granted = status.isGranted;
        break;
    }

    setState(() {
      _permissions[key]!.granted = granted;
      _permissions[key]!.isLoading = false;
    });

    _checkAllGranted();
  }

  void _checkAllGranted() {
    final requiredPermissions = _permissions.entries
        .where((e) => e.value.required)
        .map((e) => e.value.granted)
        .toList();

    setState(() {
      _allGranted =
          requiredPermissions.isNotEmpty && requiredPermissions.every((g) => g);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأذونات المطلوبة')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.security,
                              size: 48, color: AppTheme.primaryColor),
                          SizedBox(height: 12),
                          Text(
                            'نحتاج بعض الصلاحيات',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'لتشغيل التطبيق بشكل صحيح نحتاج الأذونات التالية:',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Permissions List
                    ..._permissions.entries.map(
                      (entry) => _PermissionTile(
                        state: entry.value,
                        onRequest: () => _requestPermission(entry.key),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Security Notice
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.successColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.successColor.withOpacity(0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.shield, color: AppTheme.successColor),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'بياناتك آمنة 100%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.successColor,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'جميع البيانات مشفرة على جهازك ولا يتم مشاركتها مع أي طرف ثالث بدون إذنك',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Button
            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton(
                onPressed: () {
                  context.go('/home');
                },
                child: Text(_allGranted ? 'ابدأ الاستخدام' : 'متابعة لاحقاً'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionState {
  final String title;
  final String description;
  final IconData icon;
  final bool required;
  final bool isAndroid;
  bool granted;
  bool isLoading;

  _PermissionState({
    required this.title,
    required this.description,
    required this.icon,
    this.required = false,
    this.isAndroid = false,
    this.granted = false,
    this.isLoading = false,
  });
}

class _PermissionTile extends StatelessWidget {
  final _PermissionState state;
  final VoidCallback onRequest;

  const _PermissionTile({
    required this.state,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    // Skip Android-only permissions on iOS
    if (state.isAndroid && !Platform.isAndroid) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: state.granted
                ? AppTheme.successColor.withOpacity(0.3)
                : state.required
                    ? AppTheme.errorColor.withOpacity(0.3)
                    : Colors.grey[300]!,
          ),
          borderRadius: BorderRadius.circular(12),
          color: state.granted
              ? AppTheme.successColor.withOpacity(0.05)
              : Colors.white,
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: state.granted
                    ? AppTheme.successColor.withOpacity(0.1)
                    : AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                state.granted ? Icons.check_circle : state.icon,
                color:
                    state.granted ? AppTheme.successColor : AppTheme.primaryColor,
              ),
            ),

            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        state.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (state.required) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'مطلوب',
                            style: TextStyle(
                                fontSize: 10, color: AppTheme.errorColor),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // Action Button
            if (state.granted)
              const Icon(Icons.check_circle, color: AppTheme.successColor)
            else if (state.isLoading)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              TextButton(
                onPressed: onRequest,
                child: const Text('تفعيل'),
              ),
          ],
        ),
      ),
    );
  }
}
