import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/account/repositorio_conta.dart';
import 'core/progress/repositorio_progresso.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // O progresso e o perfil são lidos antes do primeiro ecrã.
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: {RepositorioProgressoLocal.key, RepositorioContaFalso.key},
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        repositorioProgressoProvider.overrideWithValue(
          RepositorioProgressoLocal(prefs),
        ),
        repositorioContaProvider.overrideWithValue(
          RepositorioContaFalso(prefs),
        ),
      ],
      child: const DondzaApp(),
    ),
  );
}
