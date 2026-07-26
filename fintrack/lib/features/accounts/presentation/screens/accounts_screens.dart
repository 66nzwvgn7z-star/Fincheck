// FinTrack - Accounts Screens
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

// ============================================
// Accounts Screen
// ============================================

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حساباتي'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/add-account'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Balance Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryDark, AppTheme.primaryColor],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إجمالي الرصيد',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '25,430.50 ج.م',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '4 حسابات نشطة',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // E-Wallets Section
            Text(
              'المحافظ الإلكترونية',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            ..._ewalletAccounts.map(
              (account) => _AccountCard(
                name: account['name'] as String,
                number: account['number'] as String,
                balance: account['balance'] as String,
                color: account['color'] as int,
                icon: Icons.account_balance_wallet,
                onTap: () {},
              ),
            ),

            const SizedBox(height: 24),

            // Bank Accounts Section
            Text(
              'الحسابات البنكية',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            ..._bankAccounts.map(
              (account) => _AccountCard(
                name: account['name'] as String,
                number: account['number'] as String,
                balance: account['balance'] as String,
                color: account['color'] as int,
                icon: Icons.account_balance,
                onTap: () {},
              ),
            ),

            const SizedBox(height: 24),

            // Add Account Button
            OutlinedButton.icon(
              onPressed: () => context.push('/add-account'),
              icon: const Icon(Icons.add),
              label: const Text('إضافة حساب جديد'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static final _ewalletAccounts = [
    {
      'name': 'فودافون كاش',
      'number': '****5678',
      'balance': '5,230.50',
      'color': 0xFFE60000,
    },
    {
      'name': 'إنستاباي',
      'number': '****1234',
      'balance': '8,450.00',
      'color': 0xFF1A73E8,
    },
    {
      'name': 'فوري',
      'number': '****9876',
      'balance': '1,200.00',
      'color': 0xFFFFD700,
    },
  ];

  static final _bankAccounts = [
    {
      'name': 'CIB - التجاري الدولي',
      'number': '****4321',
      'balance': '10,550.00',
      'color': 0xFFB71234,
    },
  ];
}

class _AccountCard extends StatelessWidget {
  final String name;
  final String number;
  final String balance;
  final int color;
  final IconData icon;
  final VoidCallback onTap;

  const _AccountCard({
    required this.name,
    required this.number,
    required this.balance,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(color).withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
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
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    number,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$balance ج.م',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// Add Account Screen
// ============================================

class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({super.key});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'ewallet';
  String? _selectedProvider;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة حساب')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Account Type
              Row(
                children: [
                  Expanded(
                    child: _AccountTypeButton(
                      label: 'محفظة إلكترونية',
                      icon: Icons.account_balance_wallet,
                      selected: _type == 'ewallet',
                      onTap: () => setState(() => _type = 'ewallet'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AccountTypeButton(
                      label: 'حساب بنكي',
                      icon: Icons.account_balance,
                      selected: _type == 'bank',
                      onTap: () => setState(() => _type = 'bank'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Provider Selection
              Text(
                'اختر المزود',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.8,
                children: _getProviders().map((provider) {
                  return _ProviderTile(
                    name: provider.nameAr,
                    color: Color(provider.color),
                    selected: _selectedProvider == provider.id,
                    onTap: () =>
                        setState(() => _selectedProvider = provider.id),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Account Name
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'اسم الحساب',
                  hintText: 'مثال: حساب التوفير',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'الاسم مطلوب';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Account Number (masked)
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'رقم الحساب (آخر 4 أرقام)',
                  hintText: '1234',
                  prefixIcon: Icon(Icons.numbers),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'رقم الحساب مطلوب';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Initial Balance
              TextFormField(
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'الرصيد الحالي (اختياري)',
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                  suffixText: 'ج.م',
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              ElevatedButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate() &&
                      _selectedProvider != null) {
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم إضافة الحساب بنجاح')),
                    );
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('إضافة الحساب'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<FinancialProvider> _getProviders() {
    return AppConstants.providers.values
        .where((p) =>
            (_type == 'ewallet' && p.type == ProviderType.ewallet) ||
            (_type == 'bank' && p.type == ProviderType.bank))
        .toList();
  }
}

class _AccountTypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _AccountTypeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryColor.withOpacity(0.1)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryColor : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? AppTheme.primaryColor : Colors.grey,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: selected ? AppTheme.primaryColor : Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderTile extends StatelessWidget {
  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ProviderTile({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.account_balance, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? color : Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
