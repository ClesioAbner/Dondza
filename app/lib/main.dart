import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/account/repositorio_conta.dart';
import 'core/progress/repositorio_progresso.dart';
import 'core/settings/repositorio_definicoes.dart';
import 'features/caminho/data/repositorio_caminho.dart';
import 'features/conta/apagar_conta.dart';
import 'features/estudo/data/gerador_perguntas.dart';
import 'features/estudo/data/repositorio_estudo.dart';
import 'features/jogar/data/repositorio_atividade.dart';
import 'features/lembretes/servico_lembretes.dart';
import 'features/progresso/data/repositorio_registo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // As bandeiras são da flag-icons (MIT): a atribuição aparece nas licenças.
  LicenseRegistry.addLicense(() async* {
    final texto = await rootBundle.loadString('assets/licencas/flag-icons.txt');
    yield LicenseEntryWithLineBreaks(const ['flag-icons'], texto);
  });

  // O progresso, o perfil, as definições, o Caminho, o registo, a actividade
  // do dia e os documentos de estudo são lidos antes do primeiro ecrã.
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: {
        RepositorioCaminhoLocal.chave,
        RepositorioRegistoLocal.chave,
        RepositorioAtividadeLocal.chave,
        RepositorioLembretesLocal.chave,
        RepositorioEstudoLocal.chave,
        RepositorioEstudoLocal.chaveConsentimento,
        RepositorioProgressoLocal.key,
        RepositorioContaFalso.key,
        RepositorioDefinicoesLocal.key,
      },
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
        repositorioDefinicoesProvider.overrideWithValue(
          RepositorioDefinicoesLocal(prefs),
        ),
        repositorioCaminhoProvider.overrideWithValue(
          RepositorioCaminhoLocal(prefs),
        ),
        repositorioRegistoProvider.overrideWithValue(
          RepositorioRegistoLocal(prefs),
        ),
        repositorioLembretesProvider.overrideWithValue(
          RepositorioLembretesLocal(prefs),
        ),
        repositorioAtividadeProvider.overrideWithValue(
          RepositorioAtividadeLocal(prefs),
        ),
        repositorioEstudoProvider.overrideWith(
          (ref) => RepositorioEstudoLocal(
            gerador: ref.watch(geradorPerguntasProvider),
            prefs: prefs,
          ),
        ),
        // Apagar a conta apaga tudo o que está guardado.
        apagarDadosProvider.overrideWithValue(prefs.clear),
      ],
      child: const DondzaApp(),
    ),
  );
}
