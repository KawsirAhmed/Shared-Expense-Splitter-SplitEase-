import '../models/expense.dart';
import '../models/settlement.dart';

class Debt {
  final String from;
  final String to;
  final int amount;
  const Debt({required this.from, required this.to, required this.amount});
}

class BalanceCalculator {

  static Map<String, int> computeBalances({
    required List<Expense> expenses,
    required List<Settlement> settlements,
    required List<String> memberIds,
  }) {
    final balances = <String, int>{for (final id in memberIds) id: 0};
    for (final e in expenses) {
      balances[e.paidBy] = (balances[e.paidBy] ?? 0) + e.amount;
      e.shares.forEach((uid, share) {
        balances[uid] = (balances[uid] ?? 0) - share;
      });
    }
    for (final s in settlements) {
      balances[s.fromUser] = (balances[s.fromUser] ?? 0) + s.amount;
      balances[s.toUser] = (balances[s.toUser] ?? 0) - s.amount;
    }
    return balances;
  }

  /// Greedy minimum-cash-flow: match largest creditor with largest debtor.
  /// Yields the fewest payments that settle every balance.
  static List<Debt> simplifyDebts(Map<String, int> balances) {
    final creditors = <MapEntry<String, int>>[];
    final debtors = <MapEntry<String, int>>[];
    balances.forEach((id, bal) {
      if (bal > 0) {
        creditors.add(MapEntry(id, bal));
      } else if (bal < 0) {
        debtors.add(MapEntry(id, -bal));
      }
    });
    creditors.sort((a, b) => b.value.compareTo(a.value));
    debtors.sort((a, b) => b.value.compareTo(a.value));

    final debts = <Debt>[];
    int i = 0, j = 0;
    while (i < debtors.length && j < creditors.length) {
      final pay = debtors[i].value < creditors[j].value
          ? debtors[i].value
          : creditors[j].value;
      if (pay > 0) {
        debts.add(Debt(from: debtors[i].key, to: creditors[j].key, amount: pay));
      }
      debtors[i] = MapEntry(debtors[i].key, debtors[i].value - pay);
      creditors[j] = MapEntry(creditors[j].key, creditors[j].value - pay);
      if (debtors[i].value == 0) i++;
      if (creditors[j].value == 0) j++;
    }
    return debts;
  }
}