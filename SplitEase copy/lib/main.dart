import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/balance_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/group_provider.dart';
import 'providers/summary_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/groups/groups_list_screen.dart';
import 'services/firestore_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SplitEaseApp());
}

class SplitEaseApp extends StatefulWidget {
  const SplitEaseApp({super.key});
  @override
  State<SplitEaseApp> createState() => _SplitEaseAppState();
}

class _SplitEaseAppState extends State<SplitEaseApp> {
  late final FirestoreService fs;
  late final ExpenseProvider expenseProvider;

  @override
  void initState() {
    super.initState();
    fs = FirestoreService();
    expenseProvider = ExpenseProvider(fs);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: fs),
        ChangeNotifierProvider(create: (_) => AuthProvider(fs)),
        ChangeNotifierProvider(create: (_) => GroupProvider(fs)),
        ChangeNotifierProvider.value(value: expenseProvider),
        ChangeNotifierProvider(create: (_) => BalanceProvider(expenseProvider)),
        ChangeNotifierProvider(create: (_) => SummaryProvider(expenseProvider)),
      ],
      child: MaterialApp(
        title: 'SplitEase',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();
  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<GroupProvider>().bindUser(auth.user?.uid);
      }
    });
    if (auth.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isLoggedIn ? const GroupsListScreen() : const LoginScreen();
  }
}
