import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/widgets/widgets.dart';

/// Moldura das 5 abas com a `NavigationBar` do Material 3 (HANDOFF §6).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// As abas, pela ordem dos ramos do router.
  static const tabs = [
    (label: 'Trilha', icon: DzIcons.trail),
    (label: 'Estudo', icon: DzIcons.book),
    (label: 'Desafios', icon: DzIcons.swords),
    (label: 'Liga', icon: DzIcons.trophy),
    (label: 'Perfil', icon: DzIcons.user),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        // Tocar na aba atual volta à raiz dessa aba.
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          for (final tab in tabs)
            NavigationDestination(
              label: tab.label,
              icon: DzIcon(
                tab.icon,
                color: DzColors.onSurfaceVariant,
                strokeWidth: 1.8,
              ),
              selectedIcon: DzIcon(
                tab.icon,
                color: DzColors.onSecondaryContainer,
              ),
            ),
        ],
      ),
    );
  }
}
