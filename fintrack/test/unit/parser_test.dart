import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/features/parser/transaction_parser_engine.dart';
import 'package:fintrack/features/parser/providers/all_bank_parsers.dart';

void main() {
  group('VodafoneCashParser', () {
    late VodafoneCashParser parser;

    setUp(() {
      parser = VodafoneCashParser();
    });

    test('should parse receive transaction', () {
      const message =
          'Vodafone Cash: You received 500.00 EGP from 01012345678. Balance: 1250.00 EGP';
      final result = parser.parse(message);

      expect(result.success, true);
      expect(result.transaction!.type, TransactionType.credit);
      expect(result.transaction!.amount, 500.00);
      expect(result.transaction!.balance, 1250.00);
      expect(result.transaction!.counterparty, '01012345678');
    });

    test('should parse send transaction', () {
      const message =
          'Vodafone Cash: You sent 300.00 EGP to 01087654321. Balance: 950.00 EGP';
      final result = parser.parse(message);

      expect(result.success, true);
      expect(result.transaction!.type, TransactionType.debit);
      expect(result.transaction!.amount, 300.00);
      expect(result.transaction!.balance, 950.00);
    });

    test('should return failure for non-matching message', () {
      const message = 'This is not a Vodafone Cash message';
      final result = parser.parse(message);

      expect(result.success, false);
      expect(result.error, isNotNull);
    });
  });

  group('CIBParser', () {
    late CIBParser parser;

    setUp(() {
      parser = CIBParser();
    });

    test('should parse debit transaction', () {
      const message =
          'CIB: Debit of 1500.00 EGP from your account ****1234. Balance: 8500.00 EGP';
      final result = parser.parse(message);

      expect(result.success, true);
      expect(result.transaction!.type, TransactionType.debit);
      expect(result.transaction!.amount, 1500.00);
      expect(result.transaction!.balance, 8500.00);
      expect(result.transaction!.accountNumber, '1234');
    });

    test('should parse credit transaction', () {
      const message =
          'CIB: Credit of 5000.00 EGP to your account ****1234. Balance: 13500.00 EGP';
      final result = parser.parse(message);

      expect(result.success, true);
      expect(result.transaction!.type, TransactionType.credit);
      expect(result.transaction!.amount, 5000.00);
    });
  });

  group('InstaPayParser', () {
    late InstaPayParser parser;

    setUp(() {
      parser = InstaPayParser();
    });

    test('should parse transfer transaction', () {
      const message =
          'InstaPay: Transfer of 750.00 EGP to Ahmed Mohamed. Reference: IP123456';
      final result = parser.parse(message);

      expect(result.success, true);
      expect(result.transaction!.amount, 750.00);
      expect(result.transaction!.referenceNumber, 'IP123456');
    });
  });

  group('TransactionParserEngine', () {
    late TransactionParserEngine engine;

    setUp(() {
      engine = ParserRegistry.createEngine();
    });

    test('should detect financial message', () {
      const message = 'تم خصم 500.00 ج.م من حسابك';
      expect(engine.isFinancialMessage(message), true);
    });

    test('should not detect non-financial message', () {
      const message = 'Hello, how are you?';
      expect(engine.isFinancialMessage(message), false);
    });

    test('should parse message with correct parser', () {
      const message =
          'Vodafone Cash: You received 500.00 EGP from 01012345678';
      final result = engine.parseMessage(message, sender: 'Vodafone Cash');

      expect(result.success, true);
      expect(result.transaction!.providerId, 'vodafone_cash');
    });

    test('should have all parsers registered', () {
      final parsers = engine.supportedProviders;
      expect(parsers.length, greaterThan(10));
    });
  });
}
