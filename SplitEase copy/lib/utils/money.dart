import 'package:intl/intl.dart';

int? parseMoneyToCents(String input) {
  final s = input.trim().replaceAll(',', '');
  if (s.isEmpty) return null;
  final re = RegExp(r'^\d+(\.\d{1,2})?$');
  if (!re.hasMatch(s)) return null;
  final parts = s.split('.');
  final whole = int.parse(parts[0]);
  if (whole > 10_000_000) return null; 
  final frac = parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0;
  return whole * 100 + frac;
}

String formatCents(int cents, {String currency = 'BDT'}) {
  final sign = cents < 0 ? '-' : '';
  final abs = cents.abs();
  final whole = abs ~/ 100;
  final frac = (abs % 100).toString().padLeft(2, '0');
  final formatted = NumberFormat('#,##0').format(whole);
  return '$sign$formatted.$frac $currency';
}

/// Signed balance label: "You owe X", "You are owed X", "Settled"
String describeBalance(int cents, {String currency = 'BDT'}) {
  if (cents == 0) return 'Settled up';
  if (cents > 0) return 'You are owed ${formatCents(cents, currency: currency)}';
  return 'You owe ${formatCents(-cents, currency: currency)}';
}
