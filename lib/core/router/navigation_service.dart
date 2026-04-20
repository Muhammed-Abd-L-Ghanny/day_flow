import 'package:go_router/go_router.dart';

/// Provides cross-tab navigation without direct shell reference in screens.
class NavigationService {
  NavigationService._();
  static final NavigationService instance = NavigationService._();

  StatefulNavigationShell? _shell;

  void attachShell(StatefulNavigationShell shell) => _shell = shell;

  void goToTab(int index) {
    _shell?.goBranch(index, initialLocation: index == _shell!.currentIndex);
  }
}
