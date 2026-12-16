import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_flutter_practical/core/formatters/money_formatter.dart';
import 'package:wiremit_flutter_practical/core/validators/code_validator.dart';

void main() {
  group('formatUsd', () {
    test('formats two decimal places', () => expect(formatUsd(1240.5), 'USD 1240.50'));
  });

  group('isWalletCodeValid', () {
    test('accepts six digits other than the reserved failure code', () {
      expect(isWalletCodeValid('123456'), isTrue);
      expect(isWalletCodeValid('000000'), isFalse);
    });
    test('rejects wrong length and non-numeric values', () {
      expect(isWalletCodeValid('12345'), isFalse);
      expect(isWalletCodeValid('12A456'), isFalse);
    });
  });
}
