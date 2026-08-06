String formatAmount(int amountCent) {
  final sign = amountCent < 0 ? '-' : '';
  final absoluteAmountCent = amountCent.abs();
  final euros = absoluteAmountCent ~/ 100;
  final cents = (absoluteAmountCent % 100).toString().padLeft(2, '0');

  return '$sign$euros,$cents';
}

String formatAmountForInput(int amountCent) {
  final euros = amountCent ~/ 100;
  final cents = (amountCent % 100).toString().padLeft(2, '0');

  return '$euros,$cents';
}

int? parseAmountCent(String value) {
  final normalized = value.trim().replaceAll(',', '.');

  if (normalized.isEmpty) {
    return null;
  }

  final parts = normalized.split('.');

  if (parts.length > 2 || parts.first.isEmpty) {
    return null;
  }

  final euros = int.tryParse(parts.first);

  if (euros == null) {
    return null;
  }

  final centsText = parts.length == 2 ? parts[1] : '';
  final paddedCentsText = centsText.padRight(2, '0');

  if (centsText.length > 2 || int.tryParse(paddedCentsText) == null) {
    return null;
  }

  final cents = centsText.isEmpty ? 0 : int.parse(paddedCentsText);

  return euros * 100 + cents;
}
