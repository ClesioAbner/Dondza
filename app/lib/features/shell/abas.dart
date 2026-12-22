import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../core/widgets/componentes.dart';

/// Moldura das 5 abas com a `NavigationBar` do Material 3 (HANDOFF §6).
class Abas extends StatelessWidget {
  const Abas({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// As abas, pela ordem dos ramos do router.
  static const tabs = [
    (label: 'Trilha', icon: Icones.trail),
    (label: 'Estudo', icon: Icones.book),
    (label: 'Desafios', icon: Icones.swords),
    (label: 'Liga', icon: Icones.trophy),
    (label: 'Perfil', icon: Icones.user),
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
              icon: Icone(
                tab.icon,
                color: Cores.onSurfaceVariant,
                strokeWidth: 1.8,
              ),
              selectedIcon: Icone(tab.icon, color: Cores.onSecondaryContainer),
            ),
        ],
      ),
    );
  }
}
