import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Persistent Warm & Tactile bottom navigation shell hosting the 4 top-level
/// destinations: Dashboard, Timeline, Circles, and Settings.
class MainAppShell extends StatelessWidget {
  const MainAppShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scaledHeight =
        MediaQuery.textScalerOf(context).scale(48).clamp(80.0, 112.0);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.borderHairline)),
        ),
        child: NavigationBar(
          height: scaledHeight,
          backgroundColor: colors.bgSurface,
          indicatorColor: colors.accentPrimary.withValues(alpha: 0.22),
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(
                Icons.calendar_month,
                color: colors.accentPrimary,
              ),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: const Icon(Icons.view_agenda_outlined),
              selectedIcon: Icon(
                Icons.view_agenda,
                color: colors.accentPrimary,
              ),
              label: 'Timeline',
            ),
            NavigationDestination(
              icon: const Icon(Icons.groups_outlined),
              selectedIcon: Icon(
                Icons.groups,
                color: colors.accentPrimary,
              ),
              label: 'Circles',
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: Icon(
                Icons.settings,
                color: colors.accentPrimary,
              ),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
