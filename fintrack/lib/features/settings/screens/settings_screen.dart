// FinTrack - Settings Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/screens/login_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: Text(
                    user?.fullName.substring(0, 1) ?? 'U',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'المستخدم',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: user?.isManager == true
                              ? AppTheme.accentColor.withOpacity(0.1)
                              : AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          user?.isManager == true ? 'مدير' : 'مستخدم',
                          style: TextStyle(
                            fontSize: 11,
                            color: user?.isManager == true
                                ? AppTheme.accentColor
                                : AppTheme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Settings Sections
          _SettingsSection(
            title: 'عام',
            children: [
              _SettingsTile(
                icon: Icons.language,
                title: 'اللغة',
                subtitle: 'العربية',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.palette,
                title: 'المظهر',
                subtitle: 'تلقائي',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.monetization_on,
                title: 'العملة الافتراضية',
                subtitle: 'جنيه مصري (EGP)',
                onTap: () {},
              ),
            ],
          ),

          _SettingsSection(
            title: 'الإشعارات',
            children: [
              _SettingsSwitchTile(
                icon: Icons.notifications,
                title: 'إشعارات المعاملات',
                subtitle: 'تنبيه عند كل معاملة جديدة',
                value: true,
                onChanged: (_) {},
              ),
              _SettingsSwitchTile(
                icon: Icons.trending_down,
                title: 'تنبيه المصروفات',
                subtitle: 'تنبيه عند تجاوز حد معين',
                value: false,
                onChanged: (_) {},
              ),
              _SettingsSwitchTile(
                icon: Icons.sync,
                title: 'مزامنة تلقائية',
                subtitle: 'مزامنة البيانات تلقائياً',
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),

          _SettingsSection(
            title: 'الأمان',
            children: [
              _SettingsTile(
                icon: Icons.fingerprint,
                title: 'البصمة / Face ID',
                subtitle: 'تفعيل الدخول بالبصمة',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.lock,
                title: 'تغيير كلمة المرور',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.timer,
                title: 'القفل التلقائي',
                subtitle: 'بعد 5 دقائق',
                onTap: () {},
              ),
              _SettingsSwitchTile(
                icon: Icons.screenshot,
                title: 'منع لقطات الشاشة',
                subtitle: 'حماية البيانات من التصوير',
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),

          _SettingsSection(
            title: 'البيانات',
            children: [
              _SettingsTile(
                icon: Icons.cloud_upload,
                title: 'نسخ احتياطي',
                subtitle: 'آخر نسخة: اليوم 10:30 ص',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.download,
                title: 'تصدير البيانات',
                subtitle: 'Excel / PDF / CSV',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.delete_sweep,
                title: 'مسح البيانات المحلية',
                onTap: () {},
              ),
            ],
          ),

          _SettingsSection(
            title: 'حول',
            children: [
              _SettingsTile(
                icon: Icons.info,
                title: 'عن التطبيق',
                subtitle: 'FinTrack v1.0.0',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.privacy_tip,
                title: 'سياسة الخصوصية',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.description,
                title: 'الشروط والأحكام',
                onTap: () {},
              ),
              _SettingsTile(
                icon: Icons.help,
                title: 'المساعدة والدعم',
                onTap: () {},
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Logout Button
          ElevatedButton.icon(
            onPressed: () => _showLogoutDialog(context, ref),
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل الخروج'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          // Danger Zone
          TextButton(
            onPressed: () => _showDeleteAccountDialog(context),
            child: const Text(
              'حذف الحساب نهائياً',
              style: TextStyle(color: Colors.red),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(currentUserModelProvider.notifier).state = null;
              Navigator.pop(context);
              context.go('/login');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ تحذير'),
        content: const Text(
          'سيتم حذف حسابك وجميع بياناتك نهائياً. هذا الإجراء لا يمكن التراجع عنه.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              // Delete account
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف الحساب'),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8, right: 4),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
      onTap: onTap,
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      value: value,
      onChanged: onChanged,
    );
  }
}
