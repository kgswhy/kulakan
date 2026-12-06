import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'app_state.dart';
import 'data/app_database.dart';
import 'data/repository.dart';
import 'screens/auth_screens.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await AppDatabase.open(
    databaseFactory,
    p.join(await getDatabasesPath(), 'kulakan.db'),
  );
  final state = AppState(Repository(db));
  await state.restoreSession();
  runApp(KulakanApp(state: state));
}

class KulakanApp extends StatelessWidget {
  const KulakanApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Kulakan',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _Root(),
      ),
    );
  }
}

/// Shows the shop when signed in, otherwise the register screen
/// (it links to the login screen, as in the Figma flow).
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final signedIn = AppScope.of(context).user != null;
    return signedIn ? const HomeShell() : const RegisterScreen();
  }
}
