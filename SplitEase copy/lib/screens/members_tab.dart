import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/group.dart';
import '../providers/balance_provider.dart';
import '../providers/group_provider.dart';
import '../services/firestore_service.dart';
import '../utils/money.dart';

class MembersTab extends StatelessWidget {
  final Group group;
  const MembersTab({super.key, required this.group});

  Future<void> _add(BuildContext context) async {
    final email = TextEditingController();
    final user = await showDialog<dynamic>(context: context, builder: (_) => AlertDialog(
      title: const Text('Add member'),
      content: TextField(controller: email, decoration: const InputDecoration(labelText: 'Email')),
      actions: [ TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, email.text), child: const Text('Add')) ],
    ));
    if (user == null) return;
    if (!context.mounted) return;
    
    final found = await context.read<FirestoreService>().findByEmail(user);
    if (found == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No user with that email')));
      }
      return;
    }
    
    if (context.mounted) { 
      await context.read<GroupProvider>().addMember(group.id, found);
    }
  }

  Future<void> _remove(BuildContext context, String uid) async {
    final b = context.read<BalanceProvider>().balances[uid] ?? 0;
    if (b != 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Cannot remove — balance is ${formatCents(b.abs(), currency: group.currency)}')));
      return;
    }
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Remove member?'),
      content: Text('Remove ${group.nameOf(uid)} from this group?'),
      actions: [ TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')) ],
    ));
    if (ok == true && context.mounted) {
      await context.read<GroupProvider>().removeMember(group.id, uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Expanded(child: ListView(children: group.memberIds.map((uid) => ListTile(
        leading: CircleAvatar(child: Text(group.nameOf(uid).characters.first.toUpperCase())),
        title: Text(group.nameOf(uid)),
        trailing: IconButton(icon: const Icon(Icons.person_remove),
            onPressed: () => _remove(context, uid)),
      )).toList())),
      Padding(padding: const EdgeInsets.all(8),
        child: OutlinedButton.icon(onPressed: () => _add(context),
            icon: const Icon(Icons.person_add), label: const Text('Add member'))),
    ]);
  }
}
