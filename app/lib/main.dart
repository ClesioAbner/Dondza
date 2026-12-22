import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/account/account_repository.dart';
import 'core/progress/progress_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // O progresso e o perfil são lidos antes do primeiro ecrã.
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: {LocalProgressRepository.key, FakeAccountRepository.key},
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        progressRepositoryProvider.overrideWithValue(
          LocalProgressRepository(prefs),
        ),
        accountRepositoryProvider.overrideWithValue(
          FakeAccountRepository(prefs),
        ),
      ],
      child: const DondzaApp(),
    ),
  );
}
