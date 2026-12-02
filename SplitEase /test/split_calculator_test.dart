import 'package:flutter_test/flutter_test.dart';
import 'package:splitease/utils/balance_calculator.dart';
import 'package:splitease/utils/split_calculator.dart';
import 'package:splitease/models/expense.dart';
import 'package:splitease/models/settlement.dart';

void main() {
  test('equal split 100 / 3 -> sums exactly to 100', () {
    final s = SplitCalculator.equalSplit(100, ['a', 'b', 'c']);
    expect(s.values.reduce((x, y) => x + y), 100);
    expect(s.values.every((v) => v == 34 || v == 33), true);
  });

  test('percent 99% throws', () {
    expect(() => SplitCalculator.percentSplit(100, {'a': 99}),
        throwsA(isA<SplitException>()));
  });

  test('percent 100/3 splits lose nothing', () {
    final s = SplitCalculator.percentSplit(100, {'a': 33.34, 'b': 33.33, 'c': 33.33});
    expect(s.values.reduce((x, y) => x + y), 100);
  });

  test('exact split mismatch throws', () {
    expect(() => SplitCalculator.exactSplit(1000, {'a': 500, 'b': 400}),
        throwsA(isA<SplitException>()));
  });

  test('balances: paid-by-not-shared is valid', () {
    final e = Expense(id: '1', title: 'x', category: 'General', amount: 300,
        paidBy: 'a', splitType: 'exact',
        shares: {'b': 150, 'c': 150},
        createdBy: 'a', date: DateTime(2024), createdAt: DateTime(2024));
    final b = BalanceCalculator.computeBalances(
        expenses: [e], settlements: const [], memberIds: ['a', 'b', 'c']);
    expect(b['a'], 300);
    expect(b['b'], -150);
    expect(b['c'], -150);
  });

  test('settlements cancel debts', () {
    final e = Expense(id: '1', title: 'x', category: 'General', amount: 300,
        paidBy: 'a', splitType: 'equal',
        shares: {'a': 100, 'b': 100, 'c': 100},
        createdBy: 'a', date: DateTime(2024), createdAt: DateTime(2024));
    final s = Settlement(id: 's', fromUser: 'b', toUser: 'a', amount: 100, createdAt: DateTime(2024));
    final b = BalanceCalculator.computeBalances(
        expenses: [e], settlements: [s], memberIds: ['a', 'b', 'c']);
    expect(b['a'], 200);
    expect(b['b'], 0);
    expect(b['c'], -100);
    final debts = BalanceCalculator.simplifyDebts(b);
    expect(debts.length, 1);
    expect(debts.first.from, 'c');
    expect(debts.first.to, 'a');
    expect(debts.first.amount, 100);
  });
}
