// FinTrack - Orange Cash Parser
import '../transaction_parser_engine.dart';

class OrangeCashParser extends TransactionParser {
  @override
  String get providerId => 'orange_cash';

  @override
  String get providerName => 'أورانج كاش';

  @override
  List<String> get senderPatterns => ['Orange Cash', 'ORANGE'];

  @override
  List<String> get notificationPatterns => [
        'Orange Cash',
        'أورانج كاش',
        'Orange money',
      ];

  static final _receivePattern = RegExp(
    r'(?:تم\s+)?استلام\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*من\s+([\d\w]+)',
    unicode: true,
  );

  static final _sendPattern = RegExp(
    r'(?:تم\s+)?(?:تحويل|ارسال)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)\s*(?:إلى|لـ?)\s*([\d\w]+)',
    unicode: true,
  );

  static final _paymentPattern = RegExp(
    r'(?:تم\s+)?(?:دفع|سداد|شحن)\s+([\d,]+\.?\d*)\s*(?:ج\.?م?|EGP)',
    unicode: true,
  );

  static final _balancePattern = RegExp(
    r'(?:رصيدك|الرصيد الحالي):?\s*([\d,]+\.?\d*)',
    unicode: true,
  );

  @override
  ParseResult parse(String message, {SourceType source = SourceType.sms}) {
    try {
      double? amount;
      TransactionType type = TransactionType.debit;
      String? counterparty;

      // Try receive
      var match = _receivePattern.firstMatch(message);
      if (match != null) {
        amount = _parseAmount(match.group(1)!);
        type = TransactionType.credit;
        counterparty = match.group(2);
      }

      // Try send
      if (amount == null) {
        match = _sendPattern.firstMatch(message);
        if (match != null) {
          amount = _parseAmount(match.group(1)!);
          type = TransactionType.debit;
          counterparty = match.group(2);
        }
      }

      // Try payment
      if (amount == null) {
        match = _paymentPattern.firstMatch(message);
        if (match != null) {
          amount = _parseAmount(match.group(1)!);
          type = TransactionType.debit;
        }
      }

      if (amount == null || amount <= 0) {
        return ParseResult.failure('Could not extract amount from Orange Cash');
      }

      double? balance;
      final balanceMatch = _balancePattern.firstMatch(message);
      if (balanceMatch != null) {
        balance = _parseAmount(balanceMatch.group(1)!);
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

  double _parseAmount(String value) {
    return double.parse(value.replaceAll(',', ''));
  }
}
