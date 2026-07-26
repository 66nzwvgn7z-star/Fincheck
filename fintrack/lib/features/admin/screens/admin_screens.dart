// FinTrack - Admin Screens
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

// ============================================
// Admin Dashboard
// ============================================

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة الإدارة')),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.2,
        children: [
          _AdminCard(
            icon: Icons.people,
            title: 'إدارة المستخدمين',
            subtitle: '8 مستخدمين',
            color: AppTheme.primaryColor,
            onTap: () => Navigator.pushNamed(context, '/admin/users'),
          ),
          _AdminCard(
            icon: Icons.devices,
            title: 'إدارة الأجهزة',
            subtitle: '12 جهاز',
            color: AppTheme.accentColor,
            onTap: () => Navigator.pushNamed(context, '/admin/devices'),
          ),
          _AdminCard(
            icon: Icons.admin_panel_settings,
            title: 'الصلاحيات',
            subtitle: '5 أدوار',
            color: const Color(0xFF9C27B0),
            onTap: () => Navigator.pushNamed(context, '/admin/permissions'),
          ),
          _AdminCard(
            icon: Icons.analytics,
            title: 'التقارير',
            subtitle: 'تصدير وتحليل',
            color: AppTheme.successColor,
            onTap: () => Navigator.pushNamed(context, '/reports'),
          ),
          _AdminCard(
            icon: Icons.settings,
            title: 'إعدادات النظام',
            subtitle: 'تخصيصات',
            color: Colors.grey,
            onTap: () {},
          ),
          _AdminCard(
            icon: Icons.history,
            title: 'سجل النشاط',
            subtitle: 'آخر 30 يوم',
            color: const Color(0xFF795548),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _AdminCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// User Management Screen
// ============================================

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة المستخدمين'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: () => _showInviteDialog(context),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 8,
        itemBuilder: (context, index) {
          final users = [
            {'name': 'محمد أحمد', 'email': 'mohamed@example.com', 'role': 'user', 'active': true},
            {'name': 'سارة محمود', 'email': 'sara@example.com', 'role': 'accountant', 'active': true},
            {'name': 'أحمد علي', 'email': 'ahmed@example.com', 'role': 'user', 'active': true},
            {'name': 'فاطمة حسن', 'email': 'fatma@example.com', 'role': 'viewer', 'active': false},
          ];

          final user = users[index % users.length];
          return _UserTile(
            name: user['name'] as String,
            email: user['email'] as String,
            role: user['role'] as String,
            isActive: user['active'] as bool,
            onEdit: () {},
            onDelete: () {},
          );
        },
      ),
    );
  }

  void _showInviteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('دعوة مستخدم جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField(
              decoration: const InputDecoration(
                labelText: 'الدور',
                prefixIcon: Icon(Icons.badge),
              ),
              items: const [
                DropdownMenuItem(value: 'user', child: Text('مستخدم')),
                DropdownMenuItem(value: 'accountant', child: Text('محاسب')),
                DropdownMenuItem(value: 'viewer', child: Text('مشاهد')),
              ],
              onChanged: (_) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم إرسال الدعوة')),
              );
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _UserTile({
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.onEdit,
    required this.onDelete,
  });

  String _getRoleName(String role) {
    switch (role) {
      case 'manager':
        return 'مدير';
      case 'accountant':
        return 'محاسب';
      case 'viewer':
        return 'مشاهد';
      default:
        return 'مستخدم';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isActive
              ? AppTheme.primaryColor.withOpacity(0.1)
              : Colors.grey.withOpacity(0.1),
          child: Text(
            name[0],
            style: TextStyle(
              color: isActive ? AppTheme.primaryColor : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(email, style: const TextStyle(fontSize: 12)),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getRoleName(role),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isActive ? AppTheme.successColor : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  isActive ? 'نشط' : 'غير نشط',
                  style: TextStyle(
                    fontSize: 11,
                    color: isActive ? AppTheme.successColor : Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('تعديل')),
            const PopupMenuItem(value: 'permissions', child: Text('الصلاحيات')),
            const PopupMenuItem(value: 'deactivate', child: Text('تعطيل')),
            const PopupMenuItem(
              value: 'delete',
              child: Text('حذف', style: TextStyle(color: Colors.red)),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
        ),
      ),
    );
  }
}

// ============================================
// Device Management Screen
// ============================================

class DeviceManagementScreen extends StatelessWidget {
  const DeviceManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إدارة الأجهزة')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 12,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.phone_android),
              title: Text('Device ${index + 1}'),
              subtitle: const Text('آخر مزامنة: منذ ساعة'),
              trailing: Switch(
                value: index % 3 != 0,
                onChanged: (_) {},
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================
// Permissions Screen
// ============================================

class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الصلاحيات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _RoleCard(
            role: 'مدير',
            permissions: ['عرض كل المعاملات', 'إدارة المستخدمين', 'تصدير التقارير'],
            color: AppTheme.accentColor,
          ),
          _RoleCard(
            role: 'محاسب',
            permissions: ['عرض معاملات معينة', 'تصدير التقارير', 'إضافة معاملات'],
            color: AppTheme.primaryColor,
          ),
          _RoleCard(
            role: 'مستخدم',
            permissions: ['عرض معاملاته فقط', 'إضافة/تعديل معاملاته', 'تقارير شخصية'],
            color: AppTheme.successColor,
          ),
          _RoleCard(
            role: 'مشاهد',
            permissions: ['عرض فقط', 'بدون تعديل', 'بدون حذف'],
            color: Colors.grey,
          ),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String role;
  final List<String> permissions;
  final Color color;

  const _RoleCard({
    required this.role,
    required this.permissions,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.admin_panel_settings, color: color),
              const SizedBox(width: 8),
              Text(
                role,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...permissions.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: color),
                  const SizedBox(width: 8),
                  Text(p, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
