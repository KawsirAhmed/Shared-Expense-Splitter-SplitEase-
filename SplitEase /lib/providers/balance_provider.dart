import 'package:flutter/foundation.dart';
import '../utils/balance_calculator.dart';
import 'expense_provider.dart';

class BalanceProvider extends ChangeNotifier {
  final ExpenseProvider _expenses;
  List<String> _memberIds = [];
  Map<String, int> _balances = {};
  List<Debt> _debts = [];

  BalanceProvider(this._expenses) {
    _expenses.addListener(_recalc);
  }

  Map<String, int> get balances => _balances;
  List<Debt> get debts => _debts;

  void setMembers(List<String> ids) {
    // Only recalculate if the member list actually changed
    if (_memberIds.length == ids.length && _memberIds.every(ids.contains)) return;
    _memberIds = ids;
    _recalc();
  }

  void _recalc() {
    _balances = BalanceCalculator.computeBalances(
      expenses: _expenses.expenses,
      settlements: _expenses.settlements,
      memberIds: _memberIds,
    );
    _debts = BalanceCalculator.simplifyDebts(_balances);
    notifyListeners();
  }

  @override
  void dispose() {
    _expenses.removeListener(_recalc);
    super.dispose();
  }
}
