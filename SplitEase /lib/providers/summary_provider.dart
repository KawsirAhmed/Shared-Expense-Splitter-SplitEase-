import 'package:flutter/foundation.dart';
import 'expense_provider.dart';

class SummaryProvider extends ChangeNotifier {
  final ExpenseProvider _expenses;
  
  int _totalSpent = 0;
  int _totalSettled = 0;
  Map<String, int> _perCategory = {};
  Map<String, int> _perMember = {};

  SummaryProvider(this._expenses) {
    _expenses.addListener(_recalc);
    _recalc(); // Run once on startup
  }

  int get totalSpent => _totalSpent;
  int get totalSettled => _totalSettled;
  Map<String, int> get perCategory => _perCategory;
  Map<String, int> get perMember => _perMember;

  void _recalc() {
    _totalSpent = 0;
    _totalSettled = 0;
    _perCategory = {};
    _perMember = {};

    // 1. Calculate from all Expenses
    for (final e in _expenses.expenses) {
      _totalSpent += e.amount;
      _perCategory[e.category] = (_perCategory[e.category] ?? 0) + e.amount;
      _perMember[e.paidBy] = (_perMember[e.paidBy] ?? 0) + e.amount;
    }

    // 2. Calculate from all Settlements (Bill Payments)
    for (final s in _expenses.settlements) {
      _totalSettled += s.amount;
    }

    notifyListeners(); // This tells the UI to rebuild instantly
  }

  @override
  void dispose() {
    _expenses.removeListener(_recalc);
    super.dispose();
  }
}
