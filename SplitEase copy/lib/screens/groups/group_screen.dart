import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/group.dart';
import '../../providers/expense_provider.dart';
import '../../services/firestore_service.dart';
import '../balances_tab.dart';
import '../expenses/add_expense_screen.dart'; // 👈 Import AddExpenseScreen
import '../expenses/expenses_tab.dart';
import '../members_tab.dart';
import '../summary_tab.dart';

class GroupScreen extends StatefulWidget {
  final Group group;
  const GroupScreen({super.key, required this.group});
  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ExpenseProvider>().openGroup(widget.group.id);
  }

  @override
  void dispose() {
    context.read<ExpenseProvider>().openGroup(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Group?>(
      stream: context.read<FirestoreService>().groupStream(widget.group.id),
      builder: (context, snapshot) {
        final group = snapshot.data ?? widget.group;

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(group.name),
              bottom: const TabBar(tabs: [
                Tab(text: 'Expenses'),
                Tab(text: 'Balances'),
                Tab(text: 'Members'),
                Tab(text: 'Summary'),
              ]),
            ),
            body: TabBarView(children: [
              ExpensesTab(group: group),
              BalancesTab(group: group),
              MembersTab(group: group),
              SummaryTab(group: group),
            ]),
            // 👈 Added Floating Action Button to add expenses
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddExpenseScreen(group: group),
                  ),
                );
              },
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
    );
  }
}
