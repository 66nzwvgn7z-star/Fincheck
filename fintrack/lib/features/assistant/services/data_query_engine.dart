// 🤖 Data Query Engine - محرك استعلام البيانات
// يجلب البيانات من التطبيق ويقدمها للمساعد الذكي

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/local_database.dart';
import '../../core/services/providers.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../core/network/supabase_client.dart';
import 'ai_assistant_service.dart';

class DataQueryEngine {
  final AppDatabase _db;
  final SupabaseClient _supabase;
  final String _userId;

  DataQueryEngine({
    required AppDatabase db,
    required SupabaseClient supabase,
    required String userId,
  })  : _db = db,
        _supabase = supabase,
        _userId = userId;

  /// الحصول على السياق الكامل للمستخدم
  Future<AssistantContext> getFullContext() async {
    final accounts = await _getAccounts();
    final totalBalance = accounts.fold(0.0, (sum, a) => sum + (a['balance'] as num).toDouble());

    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final transactions = await _db.getTransactions(
      userId: _userId,
      from: monthStart,
      to: monthEnd,
      limit: 10000,
    );

    double monthlyIncome = 0;
    double monthlyExpenses = 0;
    final categoryBreakdown = <String, double>{};

    for (var tx in transactions) {
      if (tx.type == 'credit') {
        monthlyIncome += tx.amount;
      } else {
        monthlyExpenses += tx.amount;
        final cat = tx.categoryId ?? 'أخرى';
        categoryBreakdown[cat] = (categoryBreakdown[cat] ?? 0) + tx.amount;
      }
    }

    final recentTransactions = await _getRecentTransactions(20);

    return AssistantContext(
      totalBalance: totalBalance,
      monthlyIncome: monthlyIncome,
      monthlyExpenses: monthlyExpenses,
      totalTransactions: transactions.length,
      accountCount: accounts.length,
      categoryBreakdown: categoryBreakdown,
      recentTransactions: recentTransactions,
      accounts: accounts,
    );
  }

  /// الحصول على الحسابات
  Future<List<Map<String, dynamic>>> _getAccounts() async {
    try {
      final accounts = await _db.getAccounts(_userId);
      return accounts.map((a) => {
        'name': a.accountName,
        'provider': _getProviderName(a.providerId),
        'type': a.accountType,
        'balance': a.currentBalance,
        'number': a.accountNumber ?? '****',
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// الحصول على آخر المعاملات
  Future<List<Map<String, dynamic>>> _getRecentTransactions(int limit) async {
    try {
      final transactions = await _db.getTransactions(
        userId: _userId,
        limit: limit,
      );
      return transactions.map((tx) => {
        'id': tx.id,
        'date': _formatDate(tx.transactionDate),
        'amount': tx.amount,
        'type': tx.type,
        'description': tx.description,
        'provider': tx.providerId != null ? _getProviderName(tx.providerId!) : null,
        'category': tx.categoryId,
        'source': tx.source,
        'reference': tx.referenceNumber,
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// البحث عن معاملة بالمبلغ
  Future<List<Map<String, dynamic>>> searchByAmount(double amount) async {
    try {
      final transactions = await _db.getTransactions(
        userId: _userId,
        limit: 10000,
      );
      return transactions
          .where((tx) => (tx.amount - amount).abs() < 1)
          .map((tx) => {
            'date': _formatDate(tx.transactionDate),
            'amount': tx.amount,
            'type': tx.type,
            'description': tx.description,
            'provider': tx.providerId != null ? _getProviderName(tx.providerId!) : null,
          })
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// البحث عن معاملات بمزود معين
  Future<List<Map<String, dynamic>>> searchByProvider(String providerId) async {
    try {
      final transactions = await _db.getTransactions(
        userId: _userId,
        limit: 10000,
      );
      return transactions
          .where((tx) => tx.providerId == providerId)
          .map((tx) => {
            'date': _formatDate(tx.transactionDate),
            'amount': tx.amount,
            'type': tx.type,
            'description': tx.description,
          })
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// الحصول على ملخص شهر معين
  Future<Map<String, dynamic>> getMonthSummary(int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);

    try {
      final transactions = await _db.getTransactions(
        userId: _userId,
        from: start,
        to: end,
        limit: 10000,
      );

      double income = 0, expenses = 0;
      final categories = <String, double>{};

      for (var tx in transactions) {
        if (tx.type == 'credit') {
          income += tx.amount;
        } else {
          expenses += tx.amount;
          final cat = tx.categoryId ?? 'أخرى';
          categories[cat] = (categories[cat] ?? 0) + tx.amount;
        }
      }

      return {
        'month': '${year}/${month.toString().padLeft(2, '0')}',
        'income': income,
        'expenses': expenses,
        'net': income - expenses,
        'transaction_count': transactions.length,
        'categories': categories,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// مقارنة شهرين
  Future<Map<String, dynamic>> compareMonths(
    int year1, int month1,
    int year2, int month2,
  ) async {
    final summary1 = await getMonthSummary(year1, month1);
    final summary2 = await getMonthSummary(year2, month2);

    final diff = {
      'income_diff': (summary1['income'] as double) - (summary2['income'] as double),
      'expenses_diff': (summary1['expenses'] as double) - (summary2['expenses'] as double),
      'net_diff': (summary1['net'] as double) - (summary2['net'] as double),
    };

    return {
      'month1': summary1,
      'month2': summary2,
      'diff': diff,
    };
  }

  /// الحصول على أكبر مصروف
  Future<Map<String, dynamic>?> getLargestExpense({
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      final transactions = await _db.getTransactions(
        userId: _userId,
        type: 'debit',
        from: from,
        to: to,
        limit: 10000,
      );

      if (transactions.isEmpty) return null;

      final largest = transactions.reduce(
        (a, b) => a.amount > b.amount ? a : b,
      );

      return {
        'date': _formatDate(largest.transactionDate),
        'amount': largest.amount,
        'description': largest.description,
        'provider': largest.providerId != null ? _getProviderName(largest.providerId!) : null,
        'category': largest.categoryId,
      };
    } catch (e) {
      return null;
    }
  }

  /// حساب الزكاة
  Future<Map<String, dynamic>> calculateZakat() async {
    try {
      final accounts = await _db.getAccounts(_userId);
      final totalSavings = accounts.fold(0.0, (sum, a) => sum + a.currentBalance);

      // نصاب الزكاة (85 جرام ذهب) - سعر تقريبي
      const goldPricePerGram = 3500.0; // ج.م - يجب تحديثه
      final nisab = goldPricePerGram * 85;

      final isZakatable = totalSavings >= nisab;
      final zakatAmount = isZakatable ? totalSavings * 0.025 : 0.0;

      return {
        'total_savings': totalSavings,
        'nisab': nisab,
        'is_zakatable': isZakatable,
        'zakat_amount': zakatAmount,
        'zakat_percentage': 2.5,
        'gold_price_per_gram': goldPricePerGram,
      };
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// الحصول على متوسط المصروفات اليومية
  Future<double> getDailyAverageExpense({int days = 30}) async {
    try {
      final from = DateTime.now().subtract(Duration(days: days));
      final transactions = await _db.getTransactions(
        userId: _userId,
        type: 'debit',
        from: from,
        limit: 10000,
      );

      final total = transactions.fold(0.0, (sum, tx) => sum + tx.amount);
      return total / days;
    } catch (e) {
      return 0;
    }
  }

  /// الحصول على التصنيفات الأعلى إنفاقاً
  Future<List<Map<String, dynamic>>> getTopCategories({int limit = 5}) async {
    try {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);

      final transactions = await _db.getTransactions(
        userId: _userId,
        type: 'debit',
        from: monthStart,
        limit: 10000,
      );

      final categories = <String, double>{};
      for (var tx in transactions) {
        final cat = tx.categoryId ?? 'أخرى';
        categories[cat] = (categories[cat] ?? 0) + tx.amount;
      }

      final sorted = categories.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sorted.take(limit).map((e) => {
        'category': e.key,
        'amount': e.value,
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// مساعد: الحصول على اسم المزود
  String _getProviderName(String providerId) {
    const providers = {
      'vodafone_cash': 'فودافون كاش',
      'etisalat_cash': 'اتصالات كاش',
      'orange_cash': 'أورانج كاش',
      'we_pay': 'وي باي',
      'instapay': 'إنستاباي',
      'fawry': 'فوري',
      'cib': 'CIB',
      'nbe': 'البنك الأهلي',
      'banque_misr': 'بنك مصر',
      'qnb': 'QNB',
      'alex_bank': 'بنك الإسكندرية',
      'aaib': 'العربي الأفريقي',
    };
    return providers[providerId] ?? providerId;
  }

  /// مساعد: تنسيق التاريخ
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'اليوم ${_formatTime(date)}';
    } else if (dateOnly == yesterday) {
      return 'أمس ${_formatTime(date)}';
    } else {
      return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
    }
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? 'م' : 'ص';
    return '${hour}:${date.minute.toString().padLeft(2, '0')} $period';
  }
}

// ============================================
// Providers
// ============================================

final dataQueryEngineProvider = Provider<DataQueryEngine>((ref) {
  final db = ref.watch(databaseProvider);
  final supabase = ref.watch(supabaseClientProvider);
  final user = ref.watch(currentUserModelProvider);

  return DataQueryEngine(
    db: db,
    supabase: supabase,
    userId: user?.id ?? '',
  );
});
