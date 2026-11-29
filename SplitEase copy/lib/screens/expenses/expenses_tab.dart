import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/group.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/money.dart';
import 'add_expense_screen.dart';

class ExpensesTab extends StatelessWidget {
  final Group group;
  const ExpensesTab({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<ExpenseProvider>().expenses;
    final myUid = context.read<AuthProvider>().user!.uid;
    final df = DateFormat.yMMMd();

    if (expenses.isEmpty) {
      return const Center(child: Text('No expenses yet'));
    }
    return ListView.separated(
      itemCount: expenses.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final e = expenses[i];
        final mine = e.createdBy == myUid;
        return ListTile(
          title: Text(e.title),
          subtitle: Text('${group.nameOf(e.paidBy)} paid · ${df.format(e.date)} · ${e.category}'),
          trailing: Column(mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(formatCents(e.amount, currency: group.currency)),
              if (mine)
                Text('tap to edit', style: Theme.of(context).textTheme.bodySmall),
            ]),
          onTap: mine ? () => Navigator.push(context,
              MaterialPageRoute(builder: (_) =>
                  AddExpenseScreen(group: group, existing: e))) : null,
        );
      },
    );
  }
}
