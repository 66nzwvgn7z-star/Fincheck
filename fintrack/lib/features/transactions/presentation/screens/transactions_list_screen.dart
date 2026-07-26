// FinTrack - Transactions List Screen
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

class TransactionsListScreen extends ConsumerStatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  ConsumerState<TransactionsListScreen> createState() =>
      _TransactionsListScreenState();
}

class _TransactionsListScreenState
    extends ConsumerState<TransactionsListScreen> {
  String _filter = 'all';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المعاملات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'بحث في المعاملات...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _FilterChip(
                  label: 'الكل',
                  selected: _filter == 'all',
                  onTap: () => setState(() => _filter = 'all'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'وارد',
                  selected: _filter == 'credit',
                  onTap: () => setState(() => _filter = 'credit'),
                  color: AppTheme.creditColor,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'صادر',
                  selected: _filter == 'debit',
                  onTap: () => setState(() => _filter = 'debit'),
                  color: AppTheme.debitColor,
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'تحويلات',
                  selected: _filter == 'transfer',
                  onTap: () => setState(() => _filter = 'transfer'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'اليوم',
                  selected: _filter == 'today',
                  onTap: () => setState(() => _filter = 'today'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'هذا الأسبوع',
                  selected: _filter == 'week',
                  onTap: () => setState(() => _filter = 'week'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Transactions List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 20,
              itemBuilder: (context, index) => _buildTransactionItem(index),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-transaction'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTransactionItem(int index) {
    final transactions = [
      {'title': 'فودافون كاش', 'amount': 500.0, 'type': 'credit', 'time': '10:30 ص'},
      {'title': 'إنستاباي', 'amount': 1200.0, 'type': 'debit', 'time': '09:15 ص'},
      {'title': 'CIB', 'amount': 350.0, 'type': 'debit', 'time': 'أمس'},
      {'title': 'راتب', 'amount': 15000.0, 'type': 'credit', 'time': 'أمس'},
      {'title': 'فوري', 'amount': 280.0, 'type': 'debit', 'time': '2 يوم'},
    ];

    final tx = transactions[index % transactions.length];
    final isCredit = tx['type'] == 'credit';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              isCredit ? AppTheme.creditColor.withOpacity(0.1) : AppTheme.debitColor.withOpacity(0.1),
          child: Icon(
            isCredit ? Icons.arrow_downward : Icons.arrow_upward,
            color: isCredit ? AppTheme.creditColor : AppTheme.debitColor,
          ),
        ),
        title: Text(
          tx['title'] as String,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(tx['time'] as String),
        trailing: Text(
          '${isCredit ? '+' : '-'}${tx['amount']} ج.م',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isCredit ? AppTheme.creditColor : AppTheme.debitColor,
          ),
        ),
        onTap: () => context.push('/transaction/$index'),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تصفية المعاملات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('الفترة الزمنية'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(label: const Text('اليوم'), selected: false, onSelected: (_) {}),
                ChoiceChip(label: const Text('أسبوع'), selected: false, onSelected: (_) {}),
                ChoiceChip(label: const Text('شهر'), selected: true, onSelected: (_) {}),
                ChoiceChip(label: const Text('سنة'), selected: false, onSelected: (_) {}),
              ],
            ),
            const SizedBox(height: 16),
            const Text('الحساب'),
            const SizedBox(height: 8),
            DropdownButtonFormField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('كل الحسابات')),
                DropdownMenuItem(value: 'vodafone', child: Text('فودافون كاش')),
                DropdownMenuItem(value: 'cib', child: Text('CIB')),
              ],
              onChanged: (_) {},
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('تطبيق'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? (color ?? AppTheme.primaryColor).withOpacity(0.1)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? color ?? AppTheme.primaryColor
                : Colors.grey[300]!,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color ?? AppTheme.primaryColor : Colors.grey[700],
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
