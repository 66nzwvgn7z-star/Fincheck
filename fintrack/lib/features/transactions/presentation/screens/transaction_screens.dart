// FinTrack - Transaction Detail & Add Transaction Screens
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';

// ============================================
// Transaction Detail Screen
// ============================================

class TransactionDetailScreen extends StatelessWidget {
  final String id;

  const TransactionDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المعاملة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showDeleteDialog(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.creditColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.creditColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_downward,
                      size: 40,
                      color: AppTheme.creditColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '+500.00 ج.م',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.creditColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تحويل وارد',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Details
            _DetailRow(icon: Icons.person, label: 'من', value: '01012345678'),
            _DetailRow(
                icon: Icons.account_balance,
                label: 'الحساب',
                value: 'فودافون كاش'),
            _DetailRow(
                icon: Icons.schedule,
                label: 'التاريخ',
                value: '2024/01/15 - 10:30 ص'),
            _DetailRow(
                icon: Icons.tag, label: 'المرجع', value: 'VOD123456789'),
            _DetailRow(
                icon: Icons.category, label: 'التصنيف', value: 'تحويل وارد'),
            _DetailRow(
                icon: Icons.source, label: 'المصدر', value: 'رسالة نصية'),

            const SizedBox(height: 24),

            // Raw Message
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.message, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        'الرسالة الأصلية',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Vodafone Cash: تم استلام 500.00 ج.م من 01012345678. الرصيد الحالي: 1,250.00 ج.م. كود العملية: VOD123456789',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.share),
                    label: const Text('مشاركة'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.flag),
                    label: const Text('إبلاغ'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المعاملة'),
        content: const Text('هل أنت متأكد من حذف هذه المعاملة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ============================================
// Add Transaction Screen
// ============================================

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'debit';
  String _account = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة معاملة')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Transaction Type
              Row(
                children: [
                  Expanded(
                    child: _TypeButton(
                      label: 'مصروف',
                      icon: Icons.arrow_upward,
                      selected: _type == 'debit',
                      color: AppTheme.debitColor,
                      onTap: () => setState(() => _type = 'debit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeButton(
                      label: 'دخل',
                      icon: Icons.arrow_downward,
                      selected: _type == 'credit',
                      color: AppTheme.creditColor,
                      onTap: () => setState(() => _type = 'credit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeButton(
                      label: 'تحويل',
                      icon: Icons.swap_horiz,
                      selected: _type == 'transfer',
                      color: AppTheme.transferColor,
                      onTap: () => setState(() => _type = 'transfer'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Amount
              TextFormField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                  suffixText: 'ج.م',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'المبلغ مطلوب';
                  if (double.tryParse(value) == null) return 'مبلغ غير صحيح';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Account
              DropdownButtonFormField(
                value: _account.isEmpty ? null : _account,
                decoration: const InputDecoration(
                  labelText: 'الحساب',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'vodafone', child: Text('فودافون كاش')),
                  DropdownMenuItem(value: 'instapay', child: Text('إنستاباي')),
                  DropdownMenuItem(value: 'cib', child: Text('CIB')),
                  DropdownMenuItem(value: 'fawry', child: Text('فوري')),
                ],
                onChanged: (value) => setState(() => _account = value ?? ''),
              ),

              const SizedBox(height: 16),

              // Description
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'الوصف',
                  prefixIcon: Icon(Icons.description_outlined),
                  hintText: 'مثال: مشتريات من السوبرماركت',
                ),
              ),

              const SizedBox(height: 16),

              // Category
              DropdownButtonFormField(
                decoration: const InputDecoration(
                  labelText: 'التصنيف',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'food', child: Text('🍔 طعام وشراب')),
                  DropdownMenuItem(value: 'transport', child: Text('🚗 مواصلات')),
                  DropdownMenuItem(value: 'shopping', child: Text('🛍️ تسوق')),
                  DropdownMenuItem(value: 'bills', child: Text('📄 فواتير')),
                  DropdownMenuItem(value: 'health', child: Text('💊 صحة')),
                  DropdownMenuItem(value: 'other', child: Text('📌 أخرى')),
                ],
                onChanged: (_) {},
              ),

              const SizedBox(height: 16),

              // Date
              TextFormField(
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'التاريخ',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    // Set date
                  }
                },
              ),

              const SizedBox(height: 16),

              // Reference Number
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'رقم المرجع (اختياري)',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              ElevatedButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Save transaction
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم حفظ المعاملة بنجاح')),
                    );
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('حفظ المعاملة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? color : Colors.grey),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? color : Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
