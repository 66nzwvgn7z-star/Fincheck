// FinTrack - WE Pay Parser
import '../transaction_parser_engine.dart';

class WEPayParser extends TransactionParser {
  @override
  String get providerId => 'we_pay';

  @override
  String get providerName => 'وي باي';

  @override
  List<String> get senderPatterns => ['WE Pay', 'WE', 'Telecom Egypt'];

  @override
  List<String> get notificationPatterns => [
        'WE Pay',
        'وي باي',
        'WE money',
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
        amount = _parseAmount(match.group(1)!);
        type = TransactionType.credit;
        counterparty = match.group(2);
      }

      if (amount == null) {
        match = _sendPattern.firstMatch(message);
        if (match != null) {
          amount = _parseAmount(match.group(1)!);
          type = TransactionType.debit;
          counterparty = match.group(2);
        }
      }

      if (amount == null) {
        match = _paymentPattern.firstMatch(message);
        if (match != null) {
          amount = _parseAmount(match.group(1)!);
          type = TransactionType.debit;
        }
      }

      if (amount == null || amount <= 0) {
        return ParseResult.failure('Could not extract amount from WE Pay');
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

  double _parseAmount(String value) =>
      double.parse(value.replaceAll(',', ''));
}
