import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../models/group.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/money.dart';
import '../../utils/split_calculator.dart';

class AddExpenseScreen extends StatefulWidget {
  final Group group;
  final Expense? existing;
  const AddExpenseScreen({super.key, required this.group, this.existing});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _exact = <String, TextEditingController>{};
  final _percent = <String, TextEditingController>{};
  final _selected = <String>{};
  late DateTime _date;
  late String _paidBy;
  String _category = 'General';
  String _splitType = 'equal';
  String? _err;

  static const _categories = ['General', 'Food', 'Transport', 'Stay', 'Fun', 'Other'];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _date = e?.date ?? DateTime.now();
    _paidBy = e?.paidBy ?? widget.group.memberIds.first;
    _category = e?.category ?? 'General';
    _splitType = e?.splitType ?? 'equal';
    if (e != null) {
      _title.text = e.title;
      _amount.text = (e.amount / 100).toStringAsFixed(2);
      _selected.addAll(e.shares.keys);
      e.shares.forEach((uid, v) {
        _exact[uid] = TextEditingController(text: (v / 100).toStringAsFixed(2));
        _percent[uid] = TextEditingController(
            text: (v * 100.0 / e.amount).toStringAsFixed(2));
      });
    } else {
      _selected.addAll(widget.group.memberIds);
    }
    for (final uid in widget.group.memberIds) {
      _exact.putIfAbsent(uid, () => TextEditingController());
      _percent.putIfAbsent(uid, () => TextEditingController());
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    for (final c in _exact.values) { c.dispose(); }
    for (final c in _percent.values) { c.dispose(); }
    super.dispose();
  }

  /// Returns valid shares map or null.
  Map<String, int>? _compute() {
    final amt = parseMoneyToCents(_amount.text);
    if (amt == null || amt <= 0) return null;
    try {
      if (_splitType == 'equal') {
        if (_selected.isEmpty) return null;
        return SplitCalculator.equalSplit(amt, _selected.toList());
      } else if (_splitType == 'exact') {
        final shares = <String, int>{};
        for (final uid in widget.group.memberIds) {
          final v = parseMoneyToCents(_exact[uid]!.text) ?? 0;
          if (v > 0) shares[uid] = v;
        }
        return SplitCalculator.exactSplit(amt, shares);
      } else {
        final pct = <String, double>{};
        for (final uid in widget.group.memberIds) {
          final v = double.tryParse(_percent[uid]!.text) ?? 0;
          if (v > 0) pct[uid] = v;
        }
        return SplitCalculator.percentSplit(amt, pct);
      }
    } on SplitException {
      return null;
    }
  }

  String _validationMessage() {
    final amt = parseMoneyToCents(_amount.text);
    if (_title.text.trim().isEmpty) return 'Title required';
    if (amt == null || amt <= 0) return 'Enter a valid amount';
    if (_splitType == 'exact') {
      int sum = 0;
      for (final c in _exact.values) { sum += parseMoneyToCents(c.text) ?? 0; }
      if (sum != amt) {
        return 'Shares (${formatCents(sum)}) must equal total (${formatCents(amt)})';
      }
    }
    if (_splitType == 'percent') {
      double sum = 0;
      for (final c in _percent.values) { sum += double.tryParse(c.text) ?? 0; }
      if ((sum - 100).abs() > 0.01) {
        return 'Percentages must total 100 (got ${sum.toStringAsFixed(2)})';
      }
    }
    if (_splitType == 'equal' && _selected.isEmpty) return 'Select at least one member';
    return 'OK';
  }

  Future<void> _save() async {
    final msg = _validationMessage();
    if (msg != 'OK') {
      setState(() => _err = msg);
      return;
    }
    final shares = _compute();
    if (shares == null) {
      setState(() => _err = 'Invalid split');
      return;
    }
    final amt = parseMoneyToCents(_amount.text)!;
    final me = context.read<AuthProvider>().user!.uid;
    final exp = Expense(
      id: widget.existing?.id ?? '',
      title: _title.text.trim(),
      category: _category,
      amount: amt,
      paidBy: _paidBy,
      splitType: _splitType,
      shares: shares,
      createdBy: widget.existing?.createdBy ?? me,
      date: _date,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );
    final provider = context.read<ExpenseProvider>();
    if (widget.existing == null) {
      await provider.addExpense(exp);
    } else {
      await provider.editExpense(exp);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    await context.read<ExpenseProvider>().deleteExpense(widget.existing!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cur = widget.group.currency;
    final valid = _validationMessage() == 'OK';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add expense' : 'Edit expense'),
        actions: [ if (widget.existing != null)
          IconButton(icon: const Icon(Icons.delete), onPressed: _delete) ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
        TextField(controller: _amount, keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Amount ($cur)', helperText: 'e.g. 12.50')),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Date'),
          subtitle: Text('${_date.toLocal()}'.split(' ').first),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: _date,
                firstDate: DateTime(2000), lastDate: DateTime(2100));
            if (picked != null) setState(() => _date = picked);
          },
        ),
        DropdownButtonFormField<String>(
          initialValue: _paidBy,
          decoration: const InputDecoration(labelText: 'Paid by'),
          items: widget.group.memberIds.map((uid) =>
            DropdownMenuItem(value: uid, child: Text(widget.group.nameOf(uid)))).toList(),
          onChanged: (v) => setState(() => _paidBy = v!),
        ),
        DropdownButtonFormField<String>(
          initialValue: _category,
          decoration: const InputDecoration(labelText: 'Category'),
          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) => setState(() => _category = v!),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'equal', label: Text('Equal')),
            ButtonSegment(value: 'exact', label: Text('Exact')),
            ButtonSegment(value: 'percent', label: Text('%')),
          ],
          selected: {_splitType},
          onSelectionChanged: (s) => setState(() => _splitType = s.first),
        ),
        const SizedBox(height: 8),
        ...widget.group.memberIds.map((uid) => _row(uid, cur)),
        if (_err != null && _err != 'OK')
          Padding(padding: const EdgeInsets.only(top: 8),
              child: Text(_err!, style: const TextStyle(color: Colors.red))),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: valid ? _save : null,
          child: const Text('Save'),
        ),
      ]),
    );
  }

  Widget _row(String uid, String cur) {
    final name = widget.group.nameOf(uid);
    if (_splitType == 'equal') {
      return CheckboxListTile(
        value: _selected.contains(uid),
        title: Text(name),
        onChanged: (v) {
          setState(() {
            if (v!) {
              _selected.add(uid);
            } else {
              _selected.remove(uid);
            }
          });
        },
      );
    }
    final ctrl = _splitType == 'exact' ? _exact[uid]! : _percent[uid]!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(name)),
        SizedBox(width: 120, child: TextField(
          controller: ctrl,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            suffixText: _splitType == 'exact' ? cur : '%',
            isDense: true,
          ),
          onChanged: (_) => setState(() {}),
        )),
      ]),
    );
  }
}
