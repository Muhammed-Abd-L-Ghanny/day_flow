import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../di/injection.dart';
import '../theme/app_theme.dart';
import '../router/navigation_service.dart';
import '../../features/today/cubit/today_cubit.dart';
import '../../features/today/today_screen.dart';
import '../../features/monthly/cubit/monthly_cubit.dart';
import '../../features/monthly/monthly_screen.dart';
import '../../features/ideas/cubit/ideas_cubit.dart';
import '../../features/ideas/ideas_screen.dart';
import '../../features/ideas/idea_detail_screen.dart';
import '../../features/reminders/cubit/reminders_cubit.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/settings/settings_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => _ScaffoldWithNavBar(
        navigationShell: navigationShell,
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => BlocProvider.value(
                value: getIt<TodayCubit>(),
                child: const TodayScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/monthly',
              builder: (context, state) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: getIt<TodayCubit>()),
                  BlocProvider.value(value: getIt<MonthlyCubit>()),
                ],
                child: const MonthlyScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/ideas',
              builder: (context, state) => BlocProvider.value(
                value: getIt<IdeasCubit>()..loadIdeas(),
                child: const IdeasScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  builder: (context, state) => IdeaDetailScreen(
                    id: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reminders',
              builder: (context, state) => BlocProvider.value(
                value: getIt<RemindersCubit>()..load(),
                child: const RemindersScreen(),
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

class _ScaffoldWithNavBar extends StatefulWidget {
  final StatefulNavigationShell navigationShell;
  const _ScaffoldWithNavBar({required this.navigationShell});

  @override
  State<_ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<_ScaffoldWithNavBar> {
  @override
  void didUpdateWidget(_ScaffoldWithNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    NavigationService.instance.attachShell(widget.navigationShell);
  }

  @override
  void initState() {
    super.initState();
    NavigationService.instance.attachShell(widget.navigationShell);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: widget.navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: (index) => widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
        ),
        backgroundColor: Colors.black,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.textSecondary,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule_outlined),
            activeIcon: Icon(Icons.schedule),
            label: 'Today',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Monthly',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            activeIcon: Icon(Icons.lightbulb),
            label: 'Ideas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist_outlined),
            activeIcon: Icon(Icons.checklist),
            label: 'Later',
          ),
        ],
      ),
    );
  }
}
