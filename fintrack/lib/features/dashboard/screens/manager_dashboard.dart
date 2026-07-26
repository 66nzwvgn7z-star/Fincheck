// FinTrack - Manager Dashboard
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';

class ManagerDashboard extends ConsumerWidget {
  const ManagerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة المدير'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () => Navigator.pushNamed(context, '/admin/users'),
          ),
          IconButton(
            icon: const Icon(Icons.devices),
            onPressed: () => Navigator.pushNamed(context, '/admin/devices'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Row
            Row(
              children: [
                _StatCard(
                  title: 'الأجهزة',
                  value: '12',
                  icon: Icons.devices,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  title: 'المستخدمين',
                  value: '8',
                  icon: Icons.people,
                  color: AppTheme.accentColor,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  title: 'إجمالي الأرصدة',
                  value: '250K',
                  icon: Icons.account_balance,
                  color: AppTheme.successColor,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Manager Code Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryColor],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.key, color: Colors.white, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'كود المدير الخاص بك',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'MGR-AX7K9P',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Connected Devices
            Text(
              'الأجهزة المتصلة',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            ..._sampleDevices.map(
              (device) => _DeviceTile(
                name: device['name'] as String,
                user: device['user'] as String,
                lastSync: device['lastSync'] as String,
                balance: device['balance'] as String,
                isActive: device['isActive'] as bool,
                type: device['type'] as String,
              ),
            ),

            const SizedBox(height: 24),

            // Recent Transactions across all devices
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'آخر المعاملات (كل الأجهزة)',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('عرض الكل'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ..._sampleManagerTransactions.map(
              (tx) => _ManagerTransactionTile(
                user: tx['user'] as String,
                provider: tx['provider'] as String,
                amount: tx['amount'] as double,
                type: tx['type'] as String,
                time: tx['time'] as String,
              ),
            ),

            const SizedBox(height: 24),

            // Quick Actions
            Text(
              'إجراءات سريعة',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                _ManagerAction(
                  icon: Icons.download,
                  label: 'تصدير Excel',
                  onTap: () {},
                ),
                const SizedBox(width: 12),
                _ManagerAction(
                  icon: Icons.picture_as_pdf,
                  label: 'تقرير PDF',
                  onTap: () {},
                ),
                const SizedBox(width: 12),
                _ManagerAction(
                  icon: Icons.admin_panel_settings,
                  label: 'الصلاحيات',
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static final _sampleDevices = [
    {
      'name': 'Samsung Galaxy S24',
      'user': 'محمد أحمد',
      'lastSync': 'منذ 5 دقائق',
      'balance': '15,230 ج.م',
      'isActive': true,
      'type': 'android',
    },
    {
      'name': 'iPhone 15 Pro',
      'user': 'سارة محمود',
      'lastSync': 'منذ ساعة',
      'balance': '8,450 ج.م',
      'isActive': true,
      'type': 'ios',
    },
    {
      'name': 'Samsung A54',
      'user': 'أحمد علي',
      'lastSync': 'منذ 3 ساعات',
      'balance': '3,200 ج.م',
      'isActive': true,
      'type': 'android',
    },
    {
      'name': 'Xiaomi 13',
      'user': 'فاطمة حسن',
      'lastSync': 'أمس',
      'balance': '12,800 ج.م',
      'isActive': false,
      'type': 'android',
    },
  ];

  static final _sampleManagerTransactions = [
    {
      'user': 'محمد أحمد',
      'provider': 'فودافون كاش',
      'amount': 500.0,
      'type': 'credit',
      'time': 'منذ 10 دقائق',
    },
    {
      'user': 'سارة محمود',
      'provider': 'إنستاباي',
      'amount': 2000.0,
      'type': 'debit',
      'time': 'منذ 30 دقيقة',
    },
    {
      'user': 'أحمد علي',
      'provider': 'CIB',
      'amount': 750.0,
      'type': 'debit',
      'time': 'منذ ساعة',
    },
  ];
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final String name;
  final String user;
  final String lastSync;
  final String balance;
  final bool isActive;
  final String type;

  const _DeviceTile({
    required this.name,
    required this.user,
    required this.lastSync,
    required this.balance,
    required this.isActive,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? AppTheme.successColor.withOpacity(0.3)
              : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (type == 'android'
                      ? const Color(0xFF3DDC84)
                      : Colors.grey)
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              type == 'android' ? Icons.android : Icons.phone_iphone,
              color:
                  type == 'android' ? const Color(0xFF3DDC84) : Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  user,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppTheme.successColor
                            : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      lastSync,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                balance,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_vert, size: 20),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ManagerTransactionTile extends StatelessWidget {
  final String user;
  final String provider;
  final double amount;
  final String type;
  final String time;

  const _ManagerTransactionTile({
    required this.user,
    required this.provider,
    required this.amount,
    required this.type,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = type == 'credit';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor:
                isCredit ? AppTheme.creditColor.withOpacity(0.1) : AppTheme.debitColor.withOpacity(0.1),
            child: Icon(
              isCredit ? Icons.arrow_downward : Icons.arrow_upward,
              size: 16,
              color: isCredit ? AppTheme.creditColor : AppTheme.debitColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$user - $provider',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  time,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Text(
            '${isCredit ? '+' : '-'}${amount.toStringAsFixed(0)} ج.م',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isCredit ? AppTheme.creditColor : AppTheme.debitColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ManagerAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ManagerAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.primaryColor),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
