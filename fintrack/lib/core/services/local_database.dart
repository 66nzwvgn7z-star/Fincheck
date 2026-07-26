// FinTrack - Local Database (Drift/SQLite)
// التخزين المحلي للعمل بدون إنترنت
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'local_database.g.dart';

// ============================================
// Table Definitions
// ============================================

class LocalAccounts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get accountType => text()(); // bank, ewallet, card
  TextColumn get providerId => text()();
  TextColumn get accountName => text()();
  TextColumn get accountNumber => text().nullable()();
  RealColumn get currentBalance => real().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('EGP'))();
  IntColumn get color => integer().withDefault(const Constant(0xFF2196F3))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get accountId => text().nullable()();
  TextColumn get type => text()(); // credit, debit, transfer
  RealColumn get amount => real()();
  TextColumn get currency => text().withDefault(const Constant('EGP'))();
  TextColumn get description => text().nullable()();
  TextColumn get referenceNumber => text().nullable()();
  TextColumn get source => text()(); // notification, sms, manual
  TextColumn get providerId => text().nullable()();
  TextColumn get rawMessage => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  BoolColumn get isDuplicate => boolean().withDefault(const Constant(false))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  DateTimeColumn get transactionDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalCategories extends Table {
  TextColumn get id => text()();
  TextColumn get nameAr => text()();
  TextColumn get nameEn => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get color => integer()();
  TextColumn get type => text().nullable()(); // credit, debit, null
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class PendingSyncs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get syncType => text()(); // insert, update, delete
  TextColumn get tableName => text()();
  TextColumn get recordId => text()();
  TextColumn get data => text()(); // JSON
  DateTimeColumn get createdAt => dateTime()();
}

// ============================================
// Database Class
// ============================================

@DriftDatabase(tables: [
  LocalAccounts,
  LocalTransactions,
  LocalCategories,
  PendingSyncs,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // ============================================
  // Account Operations
  // ============================================

  Future<List<LocalAccount>> getAccounts(String userId) {
    return (select(localAccounts)
          ..where((t) => t.userId.equals(userId))
          ..where((t) => t.isActive.equals(true)))
        .get();
  }

  Future<LocalAccount?> getAccount(String id) {
    return (select(localAccounts)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertAccount(LocalAccountsCompanion account) {
    return into(localAccounts).insertOnConflictUpdate(account);
  }

  Future<void> updateBalance(String accountId, double newBalance) {
    return (update(localAccounts)..where((t) => t.id.equals(accountId)))
        .write(LocalAccountsCompanion(
      currentBalance: Value(newBalance),
      updatedAt: Value(DateTime.now()),
    ));
  }

  Future<double> getTotalBalance(String userId) async {
    final accounts = await getAccounts(userId);
    return accounts.fold(0.0, (sum, acc) => sum + acc.currentBalance);
  }

  // ============================================
  // Transaction Operations
  // ============================================

  Future<List<LocalTransaction>> getTransactions({
    required String userId,
    String? accountId,
    String? type,
    DateTime? from,
    DateTime? to,
    int limit = 50,
    int offset = 0,
  }) {
    final query = select(localTransactions)
      ..where((t) => t.userId.equals(userId));

    if (accountId != null) {
      query.where((t) => t.accountId.equals(accountId));
    }
    if (type != null) {
      query.where((t) => t.type.equals(type));
    }
    if (from != null) {
      query.where((t) => t.transactionDate.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query.where((t) => t.transactionDate.isSmallerOrEqualValue(to));
    }

    return (query
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.transactionDate, mode: OrderingMode.desc)
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  Future<LocalTransaction?> getTransaction(String id) {
    return (select(localTransactions)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertTransaction(LocalTransactionsCompanion transaction) {
    return into(localTransactions).insertOnConflictUpdate(transaction);
  }

  Future<void> markAsSynced(String transactionId) {
    return (update(localTransactions)
          ..where((t) => t.id.equals(transactionId)))
        .write(const LocalTransactionsCompanion(
      isSynced: Value(true),
    ));
  }

  Future<List<LocalTransaction>> getUnsyncedTransactions() {
    return (select(localTransactions)
          ..where((t) => t.isSynced.equals(false)))
        .get();
  }

  Future<void> deleteTransaction(String id) {
    return (delete(localTransactions)..where((t) => t.id.equals(id))).go();
  }

  // Monthly summary
  Future<Map<String, double>> getMonthlySummary(
      String userId, DateTime month) async {
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    final transactions = await getTransactions(
      userId: userId,
      from: startOfMonth,
      to: endOfMonth,
      limit: 10000,
    );

    double credits = 0;
    double debits = 0;

    for (final tx in transactions) {
      if (tx.type == 'credit') {
        credits += tx.amount;
      } else {
        debits += tx.amount;
      }
    }

    return {
      'credits': credits,
      'debits': debits,
      'net': credits - debits,
      'count': transactions.length.toDouble(),
    };
  }

  // Category breakdown
  Future<Map<String, double>> getCategoryBreakdown(
      String userId, DateTime month) async {
    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

    final transactions = await getTransactions(
      userId: userId,
      type: 'debit',
      from: startOfMonth,
      to: endOfMonth,
      limit: 10000,
    );

    final breakdown = <String, double>{};
    for (final tx in transactions) {
      final catId = tx.categoryId ?? 'other';
      breakdown[catId] = (breakdown[catId] ?? 0) + tx.amount;
    }

    return breakdown;
  }

  // ============================================
  // Pending Sync Operations
  // ============================================

  Future<void> addPendingSync(PendingSyncsCompanion sync) {
    return into(pendingSyncs).insert(sync);
  }

  Future<List<PendingSync>> getPendingSyncs() {
    return select(pendingSyncs).get();
  }

  Future<void> clearPendingSyncs() {
    return delete(pendingSyncs).go();
  }

  // ============================================
  // Search
  // ============================================

  Future<List<LocalTransaction>> searchTransactions(
      String userId, String query) {
    return (select(localTransactions)
          ..where((t) =>
              t.userId.equals(userId) &
              (t.description.like('%$query%') |
                  t.rawMessage.like('%$query%') |
                  t.referenceNumber.like('%$query%')))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.transactionDate, mode: OrderingMode.desc)
          ])
          ..limit(50))
        .get();
  }

  // ============================================
  // Cleanup
  // ============================================

  Future<void> clearAllData(String userId) async {
    await (delete(localTransactions)
          ..where((t) => t.userId.equals(userId)))
        .go();
    await (delete(localAccounts)..where((t) => t.userId.equals(userId))).go();
    await delete(pendingSyncs).go();
  }
}

// ============================================
// Connection Helper
// ============================================

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'fintrack.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
