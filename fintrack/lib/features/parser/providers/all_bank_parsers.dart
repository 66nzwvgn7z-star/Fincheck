// FinTrack - All Bank Parsers (NBE, Banque Misr, QNB, AlexBank, AAIB)
import '../transaction_parser_engine.dart';

// ============================================
// NBE - البنك الأهلي المصري
// ============================================

class NBEParser extends TransactionParser {
  @override
  String get providerId => 'nbe';

  @override
  String get providerName => 'البنك الأهلي المصري';

  @override
  List<String> get senderPatterns => ['NBE', 'Ahly'];

  @override
  List<String> get notificationPatterns => [
        'NBE',
        'الأهلي المصري',
        'البنك الاهلي',
      ];

  static final _txPattern = RegExp(
    r'(?:تم\s+)?(?:خصم|إضافة|ايداع|تحويل)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*(?:من|إلى)?\s*(?:حساب\s*)?(?:\*{4})?(\d{4})?',
    unicode: true,
  );

  static final _balancePattern = RegExp(
    r'(?:الرصيد المتبقي|الرصيد|المتبقي):?\s*([\d,]+\.?\d*)',
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      final match = _txPattern.firstMatch(message);
      if (match == null) return ParseResult.failure('Could not parse NBE message');

      final amount = double.parse(match.group(1)!.replaceAll(',', ''));
      final accountNumber = match.group(2);
      final isCredit = message.contains('إضافة') || message.contains('ايداع');

      double? balance;
      final balMatch = _balancePattern.firstMatch(message);
      if (balMatch != null) {
        balance = double.parse(balMatch.group(1)!.replaceAll(',', ''));
      }

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: isCredit ? TransactionType.credit : TransactionType.debit,
        amount: amount,
        balance: balance,
        accountNumber: accountNumber,
        timestamp: DateTime.now(),
        rawMessage: message,
        source: source,
      ));
    } catch (e) {
      return ParseResult.failure('Parse error: $e');
    }
  }
}

// ============================================
// Banque Misr - بنك مصر
// ============================================

class BanqueMisrParser extends TransactionParser {
  @override
  String get providerId => 'banque_misr';

  @override
  String get providerName => 'بنك مصر';

  @override
  List<String> get senderPatterns => ['BanqueMisr', 'BM', 'Banque Misr'];

  @override
  List<String> get notificationPatterns => ['بنك مصر', 'Banque Misr', 'BM Mobile'];

  static final _txPattern = RegExp(
    r'(?:تم\s+)?(?:خصم|إضافة|ايداع|تحويل|سحب)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP|USD)',
    unicode: true,
  );

  static final _balancePattern = RegExp(
    r'(?:الرصيد|المتبقي|Available):?\s*([\d,]+\.?\d*)',
    caseSensitive: false,
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      final match = _txPattern.firstMatch(message);
      if (match == null) return ParseResult.failure('Could not parse Banque Misr');

      final amount = double.parse(match.group(1)!.replaceAll(',', ''));
      final isCredit = message.contains('إضافة') || message.contains('ايداع');

      String currency = 'EGP';
      if (message.contains('USD')) currency = 'USD';

      double? balance;
      final balMatch = _balancePattern.firstMatch(message);
      if (balMatch != null) {
        balance = double.parse(balMatch.group(1)!.replaceAll(',', ''));
      }

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: isCredit ? TransactionType.credit : TransactionType.debit,
        amount: amount,
        currency: currency,
        balance: balance,
        timestamp: DateTime.now(),
        rawMessage: message,
        source: source,
      ));
    } catch (e) {
      return ParseResult.failure('Parse error: $e');
    }
  }
}

// ============================================
// QNB Alahli - QNB الأهلي
// ============================================

class QNBParser extends TransactionParser {
  @override
  String get providerId => 'qnb';

  @override
  String get providerName => 'QNB الأهلي';

  @override
  List<String> get senderPatterns => ['QNB', 'qnb'];

  @override
  List<String> get notificationPatterns => ['QNB', 'QNB Alahli', 'قطر الوطني'];

  static final _txPattern = RegExp(
    r'(?:Debit|Credit|Purchase|Transfer|ATM|خصم|إضافة|تحويل)\s*(?:of|:)?\s*([\d,]+\.?\d*)\s*(?:EGP|USD|ج\.?م?)',
    caseSensitive: false,
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      final match = _txPattern.firstMatch(message);
      if (match == null) return ParseResult.failure('Could not parse QNB message');

      final amount = double.parse(match.group(1)!.replaceAll(',', ''));
      final lowerMsg = message.toLowerCase();
      final isCredit = lowerMsg.contains('credit') ||
          message.contains('إضافة') ||
          lowerMsg.contains('deposit');

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: isCredit ? TransactionType.credit : TransactionType.debit,
        amount: amount,
        timestamp: DateTime.now(),
        rawMessage: message,
        source: source,
      ));
    } catch (e) {
      return ParseResult.failure('Parse error: $e');
    }
  }
}

// ============================================
// AlexBank - بنك الإسكندرية
// ============================================

class AlexBankParser extends TransactionParser {
  @override
  String get providerId => 'alex_bank';

  @override
  String get providerName => 'بنك الإسكندرية';

  @override
  List<String> get senderPatterns => ['AlexBank', 'ALEX'];

  @override
  List<String> get notificationPatterns => ['AlexBank', 'الإسكندرية', 'Alex Bank'];

  static final _txPattern = RegExp(
    r'(?:تم\s+)?(?:خصم|إضافة|شراء|تحويل|سحب)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)',
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      final match = _txPattern.firstMatch(message);
      if (match == null) return ParseResult.failure('Could not parse AlexBank');

      final amount = double.parse(match.group(1)!.replaceAll(',', ''));
      final isCredit = message.contains('إضافة') || message.contains('ايداع');

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: isCredit ? TransactionType.credit : TransactionType.debit,
        amount: amount,
        timestamp: DateTime.now(),
        rawMessage: message,
        source: source,
      ));
    } catch (e) {
      return ParseResult.failure('Parse error: $e');
    }
  }
}

// ============================================
// AAIB - البنك العربي الأفريقي
// ============================================

class AAIBParser extends TransactionParser {
  @override
  String get providerId => 'aaib';

  @override
  String get providerName => 'البنك العربي الأفريقي';

  @override
  List<String> get senderPatterns => ['AAIB', 'aaib'];

  @override
  List<String> get notificationPatterns => ['AAIB', 'العربي الأفريقي'];

  static final _txPattern = RegExp(
    r'(?:Debit|Credit|Purchase|Transfer|خصم|إضافة|تحويل)\s*(?:of|:)?\s*(?:EGP\s*)?([\d,]+\.?\d*)\s*(?:EGP|ج\.?م?)?',
    caseSensitive: false,
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      final match = _txPattern.firstMatch(message);
      if (match == null) return ParseResult.failure('Could not parse AAIB');

      final amount = double.parse(match.group(1)!.replaceAll(',', ''));
      final lowerMsg = message.toLowerCase();
      final isCredit = lowerMsg.contains('credit') || message.contains('إضافة');

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: isCredit ? TransactionType.credit : TransactionType.debit,
        amount: amount,
        timestamp: DateTime.now(),
        rawMessage: message,
        source: source,
      ));
    } catch (e) {
      return ParseResult.failure('Parse error: $e');
    }
  }
}

// ============================================
// Parser Registry - All Parsers
// ============================================

class ParserRegistry {
  static List<TransactionParser> getAllParsers() {
    return [
      // E-Wallets
      VodafoneCashParser(),
      EtisalatCashParser(),
      OrangeCashParser(),
      WEPayParser(),
      InstaPayParser(),
      FawryParser(),
      // Banks
      CIBParser(),
      NBEParser(),
      BanqueMisrParser(),
      QNBParser(),
      AlexBankParser(),
      AAIBParser(),
    ];
  }

  /// Create a fully configured parser engine
  static TransactionParserEngine createEngine() {
    return TransactionParserEngine(parsers: getAllParsers());
  }
}
