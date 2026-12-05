import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../models/settlement.dart';
import '../services/firestore_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final FirestoreService _fs;
  String? _groupId;
  StreamSubscription<List<Expense>>? _expSub;
  StreamSubscription<List<Settlement>>? _setSub;

  List<Expense> _expenses = [];
  List<Settlement> _settlements = [];

  ExpenseProvider(this._fs);

  List<Expense> get expenses => _expenses;
  List<Settlement> get settlements => _settlements;
  String? get groupId => _groupId;

  void openGroup(String? gid) {
    if (_groupId == gid) return;
    _groupId = gid;
    _expSub?.cancel();
    _setSub?.cancel();
    if (gid == null) {
      _expenses = [];
      _settlements = [];
      notifyListeners();
      return;
    }
    _expSub = _fs.expensesStream(gid).listen((e) {
      _expenses = e;
      notifyListeners();
    });
    _setSub = _fs.settlementsStream(gid).listen((s) {
      _settlements = s;
      notifyListeners();
    });
  }

  Future<void> addExpense(Expense e) => _fs.addExpense(_groupId!, e);
  Future<void> editExpense(Expense e) => _fs.updateExpense(_groupId!, e);
  Future<void> deleteExpense(String id) => _fs.deleteExpense(_groupId!, id);
  Future<void> addSettlement(Settlement s) => _fs.addSettlement(_groupId!, s);

  @override
  void dispose() {
    _expSub?.cancel();
    _setSub?.cancel();
    super.dispose();
  }
}
