import 'package:material_ui/material_ui.dart';

import 'data/models.dart';
import 'data/repository.dart';

/// Signed-in user, cart badge count and the active bottom tab.
/// [revision] bumps whenever data the tabs show has changed.
class AppState extends ChangeNotifier {
  AppState(this.repo);

  final Repository repo;
  User? user;
  int cartCount = 0;
  int revision = 0;
  final ValueNotifier<int> tab = ValueNotifier(0);

  Future<void> restoreSession() async {
    user = await repo.currentUser();
    await refresh();
  }

  Future<void> login(String identifier, String password) async {
    user = await repo.login(identifier, password);
    tab.value = 0;
    await refresh();
  }

  Future<void> register(String identifier, String password) async {
    user = await repo.register(identifier, password);
    tab.value = 0;
    await refresh();
  }

  Future<void> logout() async {
    await repo.logout();
    user = null;
    cartCount = 0;
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    user = await repo.updateName(user!.id, name);
    notifyListeners();
  }

  /// Reloads the cart badge and tells listening screens to reload their data.
  Future<void> refresh() async {
    final u = user;
    cartCount = u == null ? 0 : await repo.cartCount(u.id);
    revision++;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Read without subscribing (for callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

/// Calls [reload] on first build and again whenever [AppState.revision] changes.
mixin ReloadOnRevision<T extends StatefulWidget> on State<T> {
  int _revision = -1;

  void reload();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = AppScope.of(context).revision;
    if (r != _revision) {
      _revision = r;
      reload();
    }
  }
}
