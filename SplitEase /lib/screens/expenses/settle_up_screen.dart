import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/group.dart';
import '../../models/settlement.dart';
import '../../providers/balance_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/money.dart';

class SettleUpScreen extends StatefulWidget {
  final Group group;
  const SettleUpScreen({super.key, required this.group});
  @override
  State<SettleUpScreen> createState() => _SettleUpScreenState();
}

class _SettleUpScreenState extends State<SettleUpScreen> {
  final _amount = TextEditingController();
  late String _from;
  late String _to;

  @override
  void initState() {
    super.initState();
    _from = widget.group.memberIds.first;
    _to = widget.group.memberIds.length > 1 ? widget.group.memberIds[1] : _from;
  }

  @override
  void dispose() { _amount.dispose(); super.dispose(); }

  Future<void> _save() async {
    final amt = parseMoneyToCents(_amount.text);
    if (amt == null || amt <= 0 || _from == _to) return;

    final balances = context.read<BalanceProvider>().balances;
    final fromBal = balances[_from] ?? 0;
    final debt = (-fromBal) > 0 ? -fromBal : 0;
    
    if (amt > debt) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Amount exceeds debt'),
          content: Text('${widget.group.nameOf(_from)} owes only '
              '${formatCents(debt, currency: widget.group.currency)}. '
              'Record ${formatCents(amt, currency: widget.group.currency)} anyway?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm')),
          ],
        ),
      );
      if (ok != true) return;
    }
    
    if (!mounted) return; // FIXED: Using state's mounted property

    await context.read<ExpenseProvider>().addSettlement(Settlement(
      id: '', fromUser: _from, toUser: _to, amount: amt, createdAt: DateTime.now()));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.group.memberIds;
    return Scaffold(
      appBar: AppBar(title: const Text('Settle up')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        DropdownButtonFormField<String>(
          initialValue: _from,
          decoration: const InputDecoration(labelText: 'From'),
          items: members.map((u) => DropdownMenuItem(value: u, child: Text(widget.group.nameOf(u)))).toList(),
          onChanged: (v) => setState(() => _from = v!),
        ),
        DropdownButtonFormField<String>(
          initialValue: _to,
          decoration: const InputDecoration(labelText: 'To'),
          items: members.map((u) => DropdownMenuItem(value: u, child: Text(widget.group.nameOf(u)))).toList(),
          onChanged: (v) => setState(() => _to = v!),
        ),
        TextField(controller: _amount, keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Amount (${widget.group.currency})')),
        const SizedBox(height: 16),
        FilledButton(onPressed: _save, child: const Text('Record settlement')),
      ])),
    );
  }
}
