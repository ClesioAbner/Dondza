import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/conta/repositorio_conta.dart';
import 'core/conta/servico_autenticacao.dart';
import 'core/definicoes/repositorio_definicoes.dart';
import 'core/espera_dados.dart';
import 'design/avatares.dart';
import 'features/avisos/data/repositorio_estado.dart';
import 'features/bandeiras/data/repositorio_progresso_bandeiras.dart';
import 'features/caminho/data/repositorio_caminho.dart';
import 'features/caminho/data/repositorio_marra.dart';
import 'features/conta/apagar_conta.dart';
import 'features/estudo/data/gerador_perguntas.dart';
import 'features/estudo/data/repositorio_estudo.dart';
import 'features/lembretes/servico_lembretes.dart';
import 'features/mundo/data/repositorio_mundo.dart';
import 'features/progresso/data/repositorio_registo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Sem servidor, os dados de exemplo esperam um pouco: vêem-se os esqueletos.
  EsperaDados.tempo = EsperaDados.naApp;

  // As bandeiras são da flag-icons (MIT): a atribuição aparece nas licenças.
  LicenseRegistry.addLicense(() async* {
    final texto = await rootBundle.loadString('assets/licencas/flag-icons.txt');
    yield LicenseEntryWithLineBreaks(const ['flag-icons'], texto);
  });

  // O perfil, as definições, o Caminho (e a Marra a meio), o registo, os
  // documentos de estudo e a Volta ao mundo são lidos antes do primeiro ecrã.
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: {
        RepositorioCaminhoLocal.chave,
        RepositorioProgressoBandeirasLocal.chave,
        RepositorioCaminhoLocal.chaveAntiga,
        RepositorioMarraLocal.chave,
        RepositorioRegistoLocal.chave,
        RepositorioLembretesLocal.chave,
        RepositorioEstudoLocal.chave,
        RepositorioEstudoLocal.chaveConsentimento,
        RepositorioEstudoLocal.chavePedido,
        RepositorioEstudoLocal.chaveDicas,
        RepositorioMundoLocal.chave,
        RepositorioMundoLocal.chaveDicas,
        RepositorioMundoLocal.chaveEmbarque,
        RepositorioContaFalso.chave,
        RepositorioContaFalso.chaveUltima,
        ServicoAutenticacaoFalso.chave,
        RepositorioDefinicoesLocal.chave,
        RepositorioAvisosLocal.chave,
      },
    ),
  );

  // Os avatares ficam lidos já: o Início e o Perfil desenham-nos sem esperar.
  unawaited(
    CatalogoAvatares.preparar().then(
      (_) {},
      onError: (Object erro) => debugPrint('Avatares por ler: $erro'),
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        repositorioContaProvider.overrideWithValue(
          RepositorioContaFalso(prefs),
        ),
        servicoAutenticacaoProvider.overrideWithValue(
          ServicoAutenticacaoFalso(prefs),
        ),
        repositorioDefinicoesProvider.overrideWithValue(
          RepositorioDefinicoesLocal(prefs),
        ),
        repositorioProgressoBandeirasProvider.overrideWithValue(
          RepositorioProgressoBandeirasLocal(prefs),
        ),
        repositorioCaminhoProvider.overrideWithValue(
          RepositorioCaminhoLocal(prefs),
        ),
        repositorioMarraProvider.overrideWithValue(
          RepositorioMarraLocal(prefs),
        ),
        repositorioRegistoProvider.overrideWithValue(
          RepositorioRegistoLocal(prefs),
        ),
        repositorioLembretesProvider.overrideWithValue(
          RepositorioLembretesLocal(prefs),
        ),
        repositorioAvisosProvider.overrideWithValue(
          RepositorioAvisosLocal(prefs),
        ),
        repositorioMundoProvider.overrideWithValue(
          RepositorioMundoLocal(prefs),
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
