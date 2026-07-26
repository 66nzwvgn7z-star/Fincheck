/// FinTrack - Transaction Parser Engine
/// يحلل رسائل SMS والإشعارات ويستخرج بيانات المعاملات المالية
/// يدعم: فودافون كاش، اتصالات كاش، إنستاباي، CIB، فوري، والمزيد

import 'package:flutter/foundation.dart';

// ============================================
// Enums
// ============================================

enum TransactionType { credit, debit, transfer }

enum SourceType { notification, sms, manual, import }

// ============================================
// Models
// ============================================

class ParsedTransaction {
  final String providerId;
  final String providerName;
  final TransactionType type;
  final double amount;
  final String currency;
  final double? balance;
  final String? referenceNumber;
  final String? counterparty;
  final String? accountNumber;
  final DateTime timestamp;
  final String rawMessage;
  final SourceType source;
  final double confidence; // 0.0 - 1.0

  ParsedTransaction({
    required this.providerId,
    required this.providerName,
    required this.type,
    required this.amount,
    this.currency = 'EGP',
    this.balance,
    this.referenceNumber,
    this.counterparty,
    this.accountNumber,
    required this.timestamp,
    required this.rawMessage,
    required this.source,
    this.confidence = 1.0,
  });

  Map<String, dynamic> toJson() => {
        'provider_id': providerId,
        'provider_name': providerName,
        'type': type.name,
        'amount': amount,
        'currency': currency,
        'balance': balance,
        'reference_number': referenceNumber,
        'counterparty': counterparty,
        'account_number': accountNumber,
        'timestamp': timestamp.toIso8601String(),
        'raw_message': rawMessage,
        'source': source.name,
        'confidence': confidence,
      };

  @override
  String toString() =>
      'ParsedTransaction($providerName: ${type.name} $amount $currency'
      '${balance != null ? ', Balance: $balance' : ''}'
      '${counterparty != null ? ', Party: $counterparty' : ''})';
}

// ============================================
// Parser Result
// ============================================

class ParseResult {
  final ParsedTransaction? transaction;
  final bool success;
  final String? error;

  ParseResult.success(this.transaction)
      : success = true,
        error = null;

  ParseResult.failure(this.error)
      : success = false,
        transaction = null;
}

// ============================================
// Abstract Parser
// ============================================

abstract class TransactionParser {
  String get providerId;
  String get providerName;
  List<String> get senderPatterns;
  List<String> get notificationPatterns;

  bool canParse(String sender, String message) {
    final lowerMessage = message.toLowerCase();
    final lowerSender = sender.toLowerCase();

    for (final pattern in senderPatterns) {
      if (lowerSender.contains(pattern.toLowerCase())) return true;
    }

    for (final pattern in notificationPatterns) {
      if (lowerMessage.contains(pattern.toLowerCase())) return true;
    }

    return false;
  }

  ParseResult parse(String message, {SourceType source = SourceType.sms});
}

// ============================================
// Vodafone Cash Parser
// ============================================

class VodafoneCashParser extends TransactionParser {
  @override
  String get providerId => 'vodafone_cash';

  @override
  String get providerName => 'فودافون كاش';

  @override
  List<String> get senderPatterns => ['Vodafone Cash', 'VODAFONE'];

  @override
  List<String> get notificationPatterns => [
        'Vodafone Cash',
        'فودافون كاش',
        'رصيدك الحالي',
        'الرصيد الحالي',
      ];

  // Patterns for different transaction types
  static final _receivePattern = RegExp(
    r'(?:تم\s+)?استلام\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*من\s+([\d\w]+)',
    unicode: true,
  );

  static final _sendPattern = RegExp(
    r'(?:تم\s+)?(?:تحويل|ارسال|تحويل\s+بنكي)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*(?:إلى|لـ?)\s*([\d\w]+)',
    unicode: true,
  );

  static final _paymentPattern = RegExp(
    r'(?:تم\s+)?(?:سداد|دفع|شحن)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)',
    unicode: true,
  );

  static final _balancePattern = RegExp(
    r'(?:الرصيد الحالي|رصيدك الحالي|رصيدك):?\s*([\d,]+\.?\d*)',
    unicode: true,
  );

  static final _referencePattern = RegExp(
    r'(?:كود العملية|رقم العملية|المرجع):?\s*(\w+)',
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      double? amount;
      TransactionType type = TransactionType.debit;
      String? counterparty;

      // Try receive pattern
      var match = _receivePattern.firstMatch(message);
      if (match != null) {
        amount = _parseAmount(match.group(1)!);
        type = TransactionType.credit;
        counterparty = match.group(2);
      }

      // Try send/transfer pattern
      if (amount == null) {
        match = _sendPattern.firstMatch(message);
        if (match != null) {
          amount = _parseAmount(match.group(1)!);
          type = TransactionType.debit;
          counterparty = match.group(2);
        }
      }

      // Try payment pattern
      if (amount == null) {
        match = _paymentPattern.firstMatch(message);
        if (match != null) {
          amount = _parseAmount(match.group(1)!);
          type = TransactionType.debit;
        }
      }

      if (amount == null || amount <= 0) {
        return ParseResult.failure('Could not extract amount from message');
      }

      // Extract balance
      double? balance;
      final balanceMatch = _balancePattern.firstMatch(message);
      if (balanceMatch != null) {
        balance = _parseAmount(balanceMatch.group(1)!);
      }

      // Extract reference
      String? reference;
      final refMatch = _referencePattern.firstMatch(message);
      if (refMatch != null) {
        reference = refMatch.group(1);
      }

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: type,
        amount: amount,
        balance: balance,
        referenceNumber: reference,
        counterparty: counterparty,
        timestamp: DateTime.now(),
        rawMessage: message,
        source: source,
      ));
    } catch (e) {
      return ParseResult.failure('Parse error: $e');
    }
  }

  double _parseAmount(String value) {
    return double.parse(value.replaceAll(',', ''));
  }
}

// ============================================
// Etisalat Cash Parser
// ============================================

class EtisalatCashParser extends TransactionParser {
  @override
  String get providerId => 'etisalat_cash';

  @override
  String get providerName => 'اتصالات كاش';

  @override
  List<String> get senderPatterns => ['Etisalat Cash', 'ETISALAT'];

  @override
  List<String> get notificationPatterns => [
        'Etisalat Cash',
        'اتصالات كاش',
      ];

  static final _receivePattern = RegExp(
    r'(?:تم\s+)?استلام\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*من\s+([\d\w]+)',
    unicode: true,
  );

  static final _sendPattern = RegExp(
    r'(?:تم\s+)?(?:تحويل|ارسال)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*(?:إلى|لـ?)\s*([\d\w]+)',
    unicode: true,
  );

  static final _balancePattern = RegExp(
    r'(?:رصيدك|الرصيد):?\s*([\d,]+\.?\d*)',
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      double? amount;
      TransactionType type = TransactionType.debit;
      String? counterparty;

      var match = _receivePattern.firstMatch(message);
      if (match != null) {
        amount = double.parse(match.group(1)!.replaceAll(',', ''));
        type = TransactionType.credit;
        counterparty = match.group(2);
      }

      if (amount == null) {
        match = _sendPattern.firstMatch(message);
        if (match != null) {
          amount = double.parse(match.group(1)!.replaceAll(',', ''));
          type = TransactionType.debit;
          counterparty = match.group(2);
        }
      }

      if (amount == null || amount <= 0) {
        return ParseResult.failure('Could not extract amount');
      }

      double? balance;
      final balanceMatch = _balancePattern.firstMatch(message);
      if (balanceMatch != null) {
        balance = double.parse(balanceMatch.group(1)!.replaceAll(',', ''));
      }

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: type,
        amount: amount,
        balance: balance,
        counterparty: counterparty,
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
// InstaPay Parser
// ============================================

class InstaPayParser extends TransactionParser {
  @override
  String get providerId => 'instapay';

  @override
  String get providerName => 'إنستاباي';

  @override
  List<String> get senderPatterns => ['InstaPay', 'INSTAPAY'];

  @override
  List<String> get notificationPatterns => [
        'InstaPay',
        'إنستاباي',
        'instapay',
      ];

  static final _transferPattern = RegExp(
    r'(?:تم\s+)?(?:تحويل|استلام)\s+([\d,]+\.?\d*)\s*(?:EGP|ج\.?م?)\s*(?:إلى|من)\s*(?:حساب\s*)?([\w\s]+?)(?:\s*بنجاح)?',
    unicode: true,
  );

  static final _refPattern = RegExp(
    r'(?:المرجع|Reference):?\s*(\w+)',
    caseSensitive: false,
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      final match = _transferPattern.firstMatch(message);
      if (match == null) {
        return ParseResult.failure('Could not parse InstaPay message');
      }

      final amount = double.parse(match.group(1)!.replaceAll(',', ''));
      final counterparty = match.group(2)?.trim();

      final isReceive = message.contains('استلام');
      final type =
          isReceive ? TransactionType.credit : TransactionType.debit;

      String? reference;
      final refMatch = _refPattern.firstMatch(message);
      if (refMatch != null) {
        reference = refMatch.group(1);
      }

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: type,
        amount: amount,
        referenceNumber: reference,
        counterparty: counterparty,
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
// CIB Parser
// ============================================

class CIBParser extends TransactionParser {
  @override
  String get providerId => 'cib';

  @override
  String get providerName => 'البنك التجاري الدولي';

  @override
  List<String> get senderPatterns => ['CIB', 'cib'];

  @override
  List<String> get notificationPatterns => [
        'CIB',
        'التجاري الدولي',
      ];

  static final _transactionPattern = RegExp(
    r'(?:تم\s+)?(?:خصم|إضافة|ايداع|تحويل)\s+([\d,]+\.?\d*)\s*(?:EGP|ج\.?م?)\s*(?:من|إلى)?\s*(?:حسابكم\s*)?(?:\*{4})?(\d{4})?',
    unicode: true,
  );

  static final _balancePattern = RegExp(
    r'(?:الرصيد المتبقي|المتبقي):?\s*([\d,]+\.?\d*)',
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      final match = _transactionPattern.firstMatch(message);
      if (match == null) {
        return ParseResult.failure('Could not parse CIB message');
      }

      final amount = double.parse(match.group(1)!.replaceAll(',', ''));
      final accountNumber = match.group(2);

      final isCredit = message.contains('إضافة') || message.contains('ايداع');
      final type =
          isCredit ? TransactionType.credit : TransactionType.debit;

      double? balance;
      final balanceMatch = _balancePattern.firstMatch(message);
      if (balanceMatch != null) {
        balance = double.parse(balanceMatch.group(1)!.replaceAll(',', ''));
      }

      return ParseResult.success(ParsedTransaction(
        providerId: providerId,
        providerName: providerName,
        type: type,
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
// Fawry Parser
// ============================================

class FawryParser extends TransactionParser {
  @override
  String get providerId => 'fawry';

  @override
  String get providerName => 'فوري';

  @override
  List<String> get senderPatterns => ['Fawry', 'FAWRY', 'فوري'];

  @override
  List<String> get notificationPatterns => ['فوري', 'Fawry', 'FAWRY'];

  static final _paymentPattern = RegExp(
    r'(?:المبلغ|amount):?\s*([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)',
    caseSensitive: false,
    unicode: true,
  );

  static final _refPattern = RegExp(
    r'(?:رقم العملية|Reference|Ref):?\s*(\w+)',
    caseSensitive: false,
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      // Extract amount
      final amountMatch = _paymentPattern.firstMatch(message);
      if (amountMatch == null) {
        // Try simple number extraction
        final simpleMatch = RegExp(r'([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)')
            .firstMatch(message);
        if (simpleMatch == null) {
          return ParseResult.failure('Could not extract amount from Fawry');
        }
        final amount =
            double.parse(simpleMatch.group(1)!.replaceAll(',', ''));
        return _buildResult(amount, message, source);
      }

      final amount =
          double.parse(amountMatch.group(1)!.replaceAll(',', ''));
      return _buildResult(amount, message, source);
    } catch (e) {
      return ParseResult.failure('Parse error: $e');
    }
  }

  ParseResult _buildResult(
      double amount, String message, SourceType source) {
    String? reference;
    final refMatch = _refPattern.firstMatch(message);
    if (refMatch != null) {
      reference = refMatch.group(1);
    }

    return ParseResult.success(ParsedTransaction(
      providerId: providerId,
      providerName: providerName,
      type: TransactionType.debit,
      amount: amount,
      referenceNumber: reference,
      timestamp: DateTime.now(),
      rawMessage: message,
      source: source,
    ));
  }
}

// ============================================
// Transaction Parser Engine
// ============================================

class TransactionParserEngine {
  final List<TransactionParser> _parsers;

  TransactionParserEngine({List<TransactionParser>? parsers})
      : _parsers = parsers ??
            [
              VodafoneCashParser(),
              EtisalatCashParser(),
              InstaPayParser(),
              CIBParser(),
              FawryParser(),
            ];

  /// Register a new parser
  void addParser(TransactionParser parser) {
    _parsers.add(parser);
  }

  /// Try to parse a message from any known provider
  ParseResult parseMessage(
    String message, {
    String sender = '',
    SourceType source = SourceType.sms,
  }) {
    if (message.trim().isEmpty) {
      return ParseResult.failure('Empty message');
    }

    debugPrint('[ParserEngine] Trying to parse: "${message.substring(0, message.length > 50 ? 50 : message.length)}..."');

    // Find matching parser
    for (final parser in _parsers) {
      if (parser.canParse(sender, message)) {
        debugPrint('[ParserEngine] Matched parser: ${parser.providerName}');
        final result = parser.parse(message, source: source);
        if (result.success) {
          debugPrint('[ParserEngine] Parse success: ${result.transaction}');
          return result;
        } else {
          debugPrint(
              '[ParserEngine] Parser ${parser.providerName} failed: ${result.error}');
        }
      }
    }

    return ParseResult.failure('No matching parser found for this message');
  }

  /// Get list of supported providers
  List<Map<String, String>> get supportedProviders => _parsers
      .map((p) => {'id': p.providerId, 'name': p.providerName})
      .toList();

  /// Check if a message is a financial transaction
  bool isFinancialMessage(String message) {
    final financialKeywords = [
      'تم خصم',
      'تم استلام',
      'تم تحويل',
      'تم ايداع',
      'تم إضافة',
      'تم الدفع',
      'تم السداد',
      'رصيد',
      'ج.م',
      'EGP',
      'تحويل',
      'خصم',
      'ايداع',
    ];

    final lowerMessage = message;
    return financialKeywords
        .any((keyword) => lowerMessage.contains(keyword));
  }
}
