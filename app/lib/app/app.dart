import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme.dart';

/// Raiz da app Dondza.
class DondzaApp extends StatelessWidget {
  const DondzaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Dondza',
      debugShowCheckedModeBanner: false,
      theme: buildDondzaTheme(),
      routerConfig: appRouter,
    );
  }
}
