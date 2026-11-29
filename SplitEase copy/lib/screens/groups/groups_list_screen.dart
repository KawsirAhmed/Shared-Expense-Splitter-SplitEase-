import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/expense.dart';
import '../../models/group.dart';
import '../../models/settlement.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/firestore_service.dart';
import '../../utils/balance_calculator.dart';
import '../../utils/money.dart';
import 'create_group_screen.dart';
import 'group_screen.dart';

class GroupsListScreen extends StatelessWidget {
  const GroupsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groups = context.watch<GroupProvider>().groups;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SplitEase'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: groups.isEmpty
          ? const Center(child: Text('No groups yet — tap + to create one'))
          : ListView.builder(
              itemCount: groups.length,
              itemBuilder: (_, i) => _GroupTile(group: groups[i], uid: auth.user!.uid),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const CreateGroupScreen())),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  final Group group;
  final String uid;
  const _GroupTile({required this.group, required this.uid});

  @override
  Widget build(BuildContext context) {
    final fs = context.read<FirestoreService>();
    return StreamBuilder<List<Expense>>(
      stream: fs.expensesStream(group.id),
      builder: (c1, e1) {
        return StreamBuilder<List<Settlement>>(
          stream: fs.settlementsStream(group.id),
          builder: (c2, e2) {
            final balances = (e1.hasData && e2.hasData)
                ? BalanceCalculator.computeBalances(
                    expenses: e1.data!,
                    settlements: e2.data!,
                    memberIds: group.memberIds,
                  )
                : <String, int>{};
            final myBal = balances[uid] ?? 0;
            return ListTile(
              leading: CircleAvatar(child: Text(group.name.characters.first.toUpperCase())),
              title: Text(group.name),
              subtitle: Text('${group.memberIds.length} members · ${describeBalance(myBal, currency: group.currency)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => GroupScreen(group: group))),
            );
          },
        );
      },
    );
  }
}