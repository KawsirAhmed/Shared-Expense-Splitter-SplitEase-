import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/group.dart';
import '../providers/balance_provider.dart';
import '../utils/money.dart';
import 'expenses/settle_up_screen.dart';

class BalancesTab extends StatelessWidget {
  final Group group;
  const BalancesTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final balance = context.watch<BalanceProvider>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        context.read<BalanceProvider>().setMembers(group.memberIds);
      }
    });

    if (group.memberIds.length < 2) {
      return const Center(child: Text('Add a second member to see balances'));
    }

    return Scaffold(
      body: ListView(children: [
        ...group.memberIds.map((uid) {
          final b = balance.balances[uid] ?? 0;
          return ListTile(
            title: Text(group.nameOf(uid)),
            trailing: Text(
              b == 0 ? 'Settled' : formatCents(b.abs(), currency: group.currency),
              style: TextStyle(
                color: b > 0 ? Colors.green : (b < 0 ? Colors.red : Colors.grey),
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(b > 0 ? 'is owed' : b < 0 ? 'owes' : ''),
          );
        }),
        const Divider(),
        const Padding(
          padding: EdgeInsets.all(16), 
          child: Text('Simplified debts', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
        ),
        if (balance.debts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Everyone is settled up!'),
          ),
        ...balance.debts.map((d) => ListTile(
          leading: const Icon(Icons.arrow_forward, color: Colors.teal),
          title: Text('${group.nameOf(d.from)} → ${group.nameOf(d.to)}'),
          trailing: Text(
            formatCents(d.amount, currency: group.currency),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        )),
      ]),
      // 👈 Added Floating Action Button for Settle Up
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => SettleUpScreen(group: group))),
        icon: const Icon(Icons.payments),
        label: const Text('Settle Up'),
      ),
    );
  }
}
