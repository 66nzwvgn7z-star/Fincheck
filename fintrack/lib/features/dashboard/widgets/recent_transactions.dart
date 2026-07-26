// FinTrack - Recent Transactions Widget
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  // Sample data - in production, this comes from provider
  static final _sampleTransactions = [
    {
      'title': 'فودافون كاش',
      'subtitle': 'تحويل من 01012345678',
      'amount': 500.0,
      'type': 'credit',
      'icon': Icons.phone_android,
      'color': 0xFFE60000,
      'time': 'منذ 10 دقائق',
    },
    {
      'title': 'إنستاباي',
      'subtitle': 'تحويل إلى أحمد محمد',
      'amount': 1200.0,
      'type': 'debit',
      'icon': Icons.swap_horiz,
      'color': 0xFF1A73E8,
      'time': 'منذ ساعة',
    },
    {
      'title': 'CIB',
      'subtitle': 'خصم - مشتريات',
      'amount': 350.0,
      'type': 'debit',
      'icon': Icons.credit_card,
      'color': 0xFFB71234,
      'time': 'منذ 3 ساعات',
    },
    {
      'title': 'راتب',
      'subtitle': 'إيداع راتب شهري',
      'amount': 15000.0,
      'type': 'credit',
      'icon': Icons.payments,
      'color': 0xFF4CAF50,
      'time': 'أمس',
    },
    {
      'title': 'فوري',
      'subtitle': 'دفع فاتورة الكهرباء',
      'amount': 280.0,
      'type': 'debit',
      'icon': Icons.receipt,
      'color': 0xFFFFD700,
      'time': 'أمس',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر المعاملات',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            TextButton(
              onPressed: () => context.push('/transactions'),
              child: const Text('عرض الكل'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._sampleTransactions.map(
          (tx) => _TransactionTile(
            title: tx['title'] as String,
            subtitle: tx['subtitle'] as String,
            amount: tx['amount'] as double,
            type: tx['type'] as String,
            icon: tx['icon'] as IconData,
            color: tx['color'] as int,
            time: tx['time'] as String,
          ),
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final double amount;
  final String type;
  final IconData icon;
  final int color;
  final String time;

  const _TransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.icon,
    required this.color,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = type == 'credit';
    final txColor = isCredit ? AppTheme.creditColor : AppTheme.debitColor;

    return InkWell(
      onTap: () {
        // Navigate to transaction detail
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Color(color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Color(color)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isCredit ? '+' : '-'}${amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: txColor,
                  ),
                ),
                Text(
                  'ج.م',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
