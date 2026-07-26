// FinTrack - Transaction Provider (State Management)
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../core/network/supabase_client.dart';
import '../../core/services/local_database.dart';
import '../../features/parser/transaction_parser_engine.dart';
import '../../features/parser/providers/all_bank_parsers.dart';
import '../../services/background_sync_service.dart';

// ============================================
// Providers
// ============================================

/// Local database provider
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Parser engine provider
final parserEngineProvider = Provider<TransactionParserEngine>((ref) {
  return ParserRegistry.createEngine();
});

/// Transaction list state
class TransactionListState {
  final List<LocalTransaction> transactions;
  final bool isLoading;
  final String? error;
  final String filter;
  final String searchQuery;
  final int page;
  final bool hasMore;

  const TransactionListState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
    this.filter = 'all',
    this.searchQuery = '',
    this.page = 0,
    this.hasMore = true,
  });

  TransactionListState copyWith({
    List<LocalTransaction>? transactions,
    bool? isLoading,
    String? error,
    String? filter,
    String? searchQuery,
    int? page,
    bool? hasMore,
    bool append = false,
  }) {
    return TransactionListState(
      transactions: append
          ? [...this.transactions, ...?transactions]
          : (transactions ?? this.transactions),
      isLoading: isLoading ?? this.isLoading,
      error: error,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

/// Transaction list notifier
class TransactionListNotifier
    extends StateNotifier<TransactionListState> {
  final AppDatabase _db;
  final SupabaseClient _supabase;
  final String _userId;

  TransactionListNotifier(this._db, this._supabase, this._userId)
      : super(const TransactionListState()) {
    loadTransactions();
  }

  static const _pageSize = 20;

  /// Load transactions from local DB
  Future<void> loadTransactions({bool refresh = false}) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final page = refresh ? 0 : state.page;
      String? type;
      if (state.filter == 'credit') type = 'credit';
      if (state.filter == 'debit') type = 'debit';

      DateTime? from;
      if (state.filter == 'today') {
        from = DateTime.now().subtract(const Duration(hours: 24));
      } else if (state.filter == 'week') {
        from = DateTime.now().subtract(const Duration(days: 7));
      } else if (state.filter == 'month') {
        from = DateTime(DateTime.now().year, DateTime.now().month, 1);
      }

      final transactions = await _db.getTransactions(
        userId: _userId,
        type: type,
        from: from,
        limit: _pageSize,
        offset: page * _pageSize,
      );

      state = state.copyWith(
        transactions: transactions,
        isLoading: false,
        page: refresh ? 1 : state.page + 1,
        hasMore: transactions.length >= _pageSize,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Load more (pagination)
  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoading) return;
    await loadTransactions();
  }

  /// Set filter
  void setFilter(String filter) {
    state = state.copyWith(filter: filter);
    loadTransactions(refresh: true);
  }

  /// Search
  void search(String query) {
    state = state.copyWith(searchQuery: query);
    _performSearch();
  }

  Future<void> _performSearch() async {
    if (state.searchQuery.isEmpty) {
      await loadTransactions(refresh: true);
      return;
    }

    state = state.copyWith(isLoading: true);
    try {
      final results = await _db.searchTransactions(
        _userId,
        state.searchQuery,
      );
      state = state.copyWith(
        transactions: results,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Add transaction from parsed message
  Future<LocalTransaction?> addFromParsed(
      ParsedTransaction parsed) async {
    try {
      final id = 'local_${DateTime.now().millisecondsSinceEpoch}';
      final entry = LocalTransactionsCompanion.insert(
        id: id,
        userId: _userId,
        type: parsed.type.name,
        amount: parsed.amount,
        currency: Value(parsed.currency),
        description: Value(parsed.counterparty),
        referenceNumber: Value(parsed.referenceNumber),
        source: parsed.source.name,
        providerId: Value(parsed.providerId),
        rawMessage: Value(parsed.rawMessage),
        status: const Value('pending'),
        transactionDate: parsed.timestamp,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _db.insertTransaction(entry);

      // Update account balance if applicable
      if (parsed.balance != null) {
        // Find account and update
        final accounts = await _db.getAccounts(_userId);
        for (final acc in accounts) {
          if (acc.providerId == parsed.providerId) {
            await _db.updateBalance(acc.id, parsed.balance!);
            break;
          }
        }
      }

      // Queue sync
      final syncService = SyncService();
      await syncService.queueSync(PendingSync(
        id: id,
        type: 'transaction_insert',
        data: {'transaction': entry.toString()},
        execute: () async {
          await _supabase.from('transactions').insert({
            'user_id': _userId,
            'type': parsed.type.name,
            'amount': parsed.amount,
            'currency': parsed.currency,
            'description': parsed.counterparty,
            'reference_number': parsed.referenceNumber,
            'source': parsed.source.name,
            'provider_id': parsed.providerId,
            'transaction_date': parsed.timestamp.toIso8601String(),
          });
          await _db.markAsSynced(id);
        },
      ));

      // Reload
      await loadTransactions(refresh: true);

      return await _db.getTransaction(id);
    } catch (e) {
      return null;
    }
  }

  /// Delete transaction
  Future<void> deleteTransaction(String id) async {
    await _db.deleteTransaction(id);
    await loadTransactions(refresh: true);
  }

  /// Refresh from server
  Future<void> refreshFromServer() async {
    try {
      final data = await _supabase
          .from('transactions')
          .select()
          .eq('user_id', _userId)
          .order('transaction_date', ascending: false)
          .limit(100);

      for (final item in data) {
        await _db.insertTransaction(LocalTransactionsCompanion.insert(
          id: item['id'],
          userId: _userId,
          accountId: Value(item['account_id']),
          type: item['type'],
          amount: (item['amount'] as num).toDouble(),
          currency: Value(item['currency'] ?? 'EGP'),
          description: Value(item['description']),
          referenceNumber: Value(item['reference_number']),
          source: item['source'],
          providerId: Value(item['provider_id']),
          categoryId: Value(item['category_id']),
          status: Value(item['status'] ?? 'confirmed'),
          transactionDate: DateTime.parse(item['transaction_date']),
          createdAt: DateTime.parse(item['created_at']),
          updatedAt: DateTime.now(),
          isSynced: const Value(true),
        ));
      }

      await loadTransactions(refresh: true);
    } catch (e) {
      // Silent fail for background refresh
    }
  }
}

/// Main transaction provider
final transactionListProvider =
    StateNotifierProvider<TransactionListNotifier, TransactionListState>((ref) {
  final db = ref.watch(databaseProvider);
  final supabase = ref.watch(supabaseClientProvider);
  final user = ref.watch(currentUserModelProvider);

  return TransactionListNotifier(db, supabase, user?.id ?? '');
});

// ============================================
// Account Provider
// ============================================

class AccountListNotifier extends StateNotifier<List<LocalAccount>> {
  final AppDatabase _db;
  final SupabaseClient _supabase;
  final String _userId;

  AccountListNotifier(this._db, this._supabase, this._userId) : super([]) {
    loadAccounts();
  }

  Future<void> loadAccounts() async {
    state = await _db.getAccounts(_userId);
  }

  Future<void> addAccount({
    required String providerId,
    required String accountType,
    required String accountName,
    String? accountNumber,
    double initialBalance = 0,
    int color = 0xFF2196F3,
  }) async {
    final id = 'local_${DateTime.now().millisecondsSinceEpoch}';
    await _db.insertAccount(LocalAccountsCompanion.insert(
      id: id,
      userId: _userId,
      accountType: accountType,
      providerId: providerId,
      accountName: accountName,
      accountNumber: Value(accountNumber),
      currentBalance: Value(initialBalance),
      color: Value(color),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));

    // Sync to server
    try {
      await _supabase.from('accounts').insert({
        'user_id': _userId,
        'account_type': accountType,
        'provider_id': providerId,
        'account_name': accountName,
        'account_number': accountNumber,
        'current_balance': initialBalance,
        'color': '#${color.toRadixString(16).substring(2)}',
      });
    } catch (_) {}

    await loadAccounts();
  }

  Future<double> getTotalBalance() async {
    return await _db.getTotalBalance(_userId);
  }
}

final accountListProvider =
    StateNotifierProvider<AccountListNotifier, List<LocalAccount>>((ref) {
  final db = ref.watch(databaseProvider);
  final supabase = ref.watch(supabaseClientProvider);
  final user = ref.watch(currentUserModelProvider);

  return AccountListNotifier(db, supabase, user?.id ?? '');
});

// ============================================
// Dashboard Provider
// ============================================

class DashboardState {
  final double totalBalance;
  final double monthlyCredits;
  final double monthlyDebits;
  final double monthlyNet;
  final Map<String, double> categoryBreakdown;
  final bool isLoading;

  const DashboardState({
    this.totalBalance = 0,
    this.monthlyCredits = 0,
    this.monthlyDebits = 0,
    this.monthlyNet = 0,
    this.categoryBreakdown = const {},
    this.isLoading = false,
  });

  DashboardState copyWith({
    double? totalBalance,
    double? monthlyCredits,
    double? monthlyDebits,
    double? monthlyNet,
    Map<String, double>? categoryBreakdown,
    bool? isLoading,
  }) {
    return DashboardState(
      totalBalance: totalBalance ?? this.totalBalance,
      monthlyCredits: monthlyCredits ?? this.monthlyCredits,
      monthlyDebits: monthlyDebits ?? this.monthlyDebits,
      monthlyNet: monthlyNet ?? this.monthlyNet,
      categoryBreakdown: categoryBreakdown ?? this.categoryBreakdown,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final AppDatabase _db;
  final String _userId;

  DashboardNotifier(this._db, this._userId)
      : super(const DashboardState()) {
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    state = state.copyWith(isLoading: true);

    try {
      final totalBalance = await _db.getTotalBalance(_userId);
      final summary = await _db.getMonthlySummary(_userId, DateTime.now());
      final breakdown =
          await _db.getCategoryBreakdown(_userId, DateTime.now());

      state = state.copyWith(
        totalBalance: totalBalance,
        monthlyCredits: summary['credits'] ?? 0,
        monthlyDebits: summary['debits'] ?? 0,
        monthlyNet: summary['net'] ?? 0,
        categoryBreakdown: breakdown,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  final db = ref.watch(databaseProvider);
  final user = ref.watch(currentUserModelProvider);
  return DashboardNotifier(db, user?.id ?? '');
});
