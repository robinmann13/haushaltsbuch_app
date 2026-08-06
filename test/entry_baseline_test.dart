import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_app/core/utils/money_utils.dart';
import 'package:haushaltsbuch_app/models/entry.dart';
import 'package:haushaltsbuch_app/models/entry_category.dart';

void main() {
  group('money utils', () {
    test('parses comma and dot amounts as cents', () {
      expect(parseAmountCent('12,50'), 1250);
      expect(parseAmountCent('12.5'), 1250);
      expect(parseAmountCent('12'), 1200);
    });

    test('rejects invalid amounts', () {
      expect(parseAmountCent(''), isNull);
      expect(parseAmountCent('abc'), isNull);
      expect(parseAmountCent('12,345'), isNull);
      expect(parseAmountCent(',50'), isNull);
    });

    test('formats cents for display and input', () {
      expect(formatAmount(1250), '12,50');
      expect(formatAmount(-1250), '-12,50');
      expect(formatAmountForInput(1205), '12,05');
    });
  });

  group('entry model baseline', () {
    test('creates year-month keys', () {
      expect(yearMonthFromDate(DateTime(2026, 8, 6)), '2026-08');
      expect(yearMonthFromDate(DateTime(2026, 12, 31)), '2026-12');
    });

    test('returns categories by transaction type', () {
      expect(
        categoriesForTransactionType(TransactionType.expense),
        contains('01_Lebensmittel'),
      );
      expect(
        categoriesForTransactionType(TransactionType.income),
        contains('Gehalt'),
      );
    });

    test('returns note suggestions for known categories', () {
      expect(
        noteSuggestionsForCategory('01_Lebensmittel'),
        contains('Supermarkt'),
      );
      expect(noteSuggestionsForCategory('Unbekannt'), isEmpty);
    });
  });
}
