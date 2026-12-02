import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/firestore_service.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});
  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final List<AppUser> _members = [];
  String? _err;
  bool _busy = false;

  Future<void> _addByEmail() async {
    setState(() => _err = null);
    final u = await context.read<FirestoreService>().findByEmail(_email.text);
    if (u == null) { setState(() => _err = 'No user with that email'); return; }
    if (_members.any((m) => m.uid == u.uid)) { setState(() => _err = 'Already added'); return; }
    setState(() => _members.add(u));
    _email.clear();
  }

  Future<void> _create() async {
    final auth = context.read<AuthProvider>();
    final me = auth.profile;
    if (me == null) return;
    if (_name.text.trim().isEmpty) { setState(() => _err = 'Name is required'); return; }
    setState(() { _busy = true; _err = null; });
    try {
      await context.read<GroupProvider>().createGroup(
        name: _name.text,
        creator: me,
        members: _members,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create group')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Group name')),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: TextField(controller: _email, decoration: const InputDecoration(labelText: 'Add member by email'))),
            IconButton(onPressed: _addByEmail, icon: const Icon(Icons.add)),
          ]),
          if (_err != null) Text(_err!, style: const TextStyle(color: Colors.red)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: _members.map((m) =>
            Chip(label: Text(m.name), onDeleted: () => setState(() => _members.remove(m)))).toList()),
          const Spacer(),
          FilledButton(onPressed: _busy ? null : _create, child: const Text('Create')),
        ]),
      ),
    );
  }
}
