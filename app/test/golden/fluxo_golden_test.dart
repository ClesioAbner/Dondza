// Capturas dos ecrãs do fluxo novo, para comparar com
// `dondza-fluxo/dondza-fluxo/ecras/png/<ID>.png` (393 × 852, com 40 dp de
// barra de estado e 20 dp de barra de gestos).
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/imagens.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/conta/a_preparar_screen.dart';
import 'package:dondza/features/conta/rascunho_conta.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart'
    show AssetImage, EditableText, FocusManager, precacheImage;
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// A barra de gestos dos PNG do fluxo.
const _gestos = gestosFluxo;

const _capturar = capturarFluxo;

/// Escreve [texto] no campo número [campo] e tira o cursor, como nos PNG.
Future<void> _escrever(WidgetTester tester, String texto, {int campo = 0}) {
  return tester.enterText(find.byType(EditableText).at(campo), texto);
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.tap(find.text(texto).last);
  await esperar(tester);
}

/// Uma lição de Matemática com as perguntas do PNG ([quizPng]).
final _licaoPng = Rotas.licao('mat', NivelTrilha.iniciante, 2);

/// Responde às duas primeiras perguntas da lição: o PNG mostra a «3/5».
Future<void> _ateAPergunta3(WidgetTester tester) async {
  for (var i = 0; i < 2; i++) {
    await _tocar(tester, 'x = 4');
    await _tocar(tester, 'Verificar');
    await _tocar(tester, 'Continuar');
  }
}

/// Preenche o CriarPerfil com os valores dos HTML.
Future<void> _preencherPerfil(WidgetTester tester) async {
  await _escrever(tester, 'Ayrton Macamo');
  await _escrever(tester, 'Escola Secundária Josina Machel', campo: 1);
  await _escrever(tester, 'Maputo', campo: 2);
  FocusManager.instance.primaryFocus?.unfocus();
  await esperar(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('etapa 1', () {
    testWidgets('Home', (tester) => _capturar(tester, Rotas.inicio, 'Home'));

    testWidgets(
      'Pergunta',
      (tester) => _capturar(
        tester,
        _licaoPng,
        'Pergunta',
        extra: quizPng(),
        preparar: _ateAPergunta3,
      ),
    );

    // Os HTML não desenham a opção certa nem a errada: esta captura guarda o
    // que a app mostra depois de «Verificar» com a resposta errada.
    testWidgets(
      'Pergunta depois de verificar',
      (tester) => _capturar(
        tester,
        _licaoPng,
        'Pergunta_verificada',
        extra: quizPng(),
        preparar: (tester) async {
          await _ateAPergunta3(tester);
          await _tocar(tester, 'x = 6');
          await _tocar(tester, 'Verificar');
        },
      ),
    );
  });

  group('etapa 2: entrada', () {
    testWidgets('Splash', (tester) async {
      debugDisableShadows = false;
      try {
        await pumpDondza(
          tester,
          Rotas.splash,
          overrides: sessao(profile: null),
          bottomInset: _gestos,
        );
        await tester.pump(const Duration(milliseconds: 500));
        await expectScreen('Splash');
      } finally {
        debugDisableShadows = true;
      }
    });

    testWidgets(
      'Capa',
      (tester) => _capturar(tester, Rotas.capa, 'Capa', perfil: null),
    );

    for (final pagina in [1, 2, 3]) {
      testWidgets(
        'Walk$pagina',
        (tester) =>
            _capturar(tester, Rotas.walk(pagina), 'Walk$pagina', perfil: null),
      );
    }
  });

  group('etapa 2: conta', () {
    testWidgets(
      'Login',
      (tester) => _capturar(tester, Rotas.login, 'Login', perfil: null),
    );

    testWidgets(
      'Email',
      (tester) => _capturar(
        tester,
        Rotas.email,
        'Email',
        perfil: null,
        preparar: (tester) async {
          await _escrever(tester, 'ana.macuacua@gmail.com');
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );

    testWidgets(
      'Codigo',
      (tester) => _capturar(
        tester,
        Rotas.email,
        'Codigo',
        perfil: null,
        preparar: (tester) async {
          await _escrever(tester, 'ana.macuacua@gmail.com');
          await tester.pump();
          await _tocar(tester, 'Enviar código');
          await _escrever(tester, '481');
          // O PNG mostra «0:42».
          await tester.pump(const Duration(seconds: 12));
        },
      ),
    );

    testWidgets(
      'CriarPerfil',
      (tester) => _capturar(
        tester,
        Rotas.criarPerfil,
        'CriarPerfil',
        perfil: null,
        preparar: _preencherPerfil,
      ),
    );

    testWidgets(
      'Classe',
      (tester) => _capturar(
        tester,
        Rotas.criarPerfil,
        'Classe',
        perfil: null,
        preparar: (tester) async {
          await _preencherPerfil(tester);
          await _tocar(tester, 'Classe');
        },
      ),
    );

    testWidgets(
      'Objectivo',
      (tester) => _capturar(tester, Rotas.objectivo, 'Objectivo', perfil: null),
    );

    testWidgets(
      'Dados',
      (tester) => _capturar(tester, Rotas.dados, 'Dados', perfil: null),
    );

    // Sem esperar pelas imagens: ao fim de 1,6 s segue sozinho para o Plano.
    testWidgets('APreparar', (tester) async {
      debugDisableShadows = false;
      try {
        await pumpDondza(
          tester,
          Rotas.aPreparar,
          overrides: sessao(profile: null),
          bottomInset: _gestos,
        );
        final ecra = tester.element(find.byType(EcraAPreparar));
        await tester.runAsync(
          () => precacheImage(AssetImage(Imagens.mascot('pensa')), ecra),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(EcraAPreparar), findsOneWidget);
        await expectScreen('APreparar');
      } finally {
        debugDisableShadows = true;
      }
    });

    // Uma conta nova tem o lembrete às 18h, como no PNG.
    testWidgets(
      'Plano',
      (tester) => _capturar(
        tester,
        Rotas.plano,
        'Plano',
        perfil: RepositorioContaFalso.sample.copyWith(
          reminderHour: RascunhoConta.horaLembrete,
        ),
      ),
    );
  });

  group('etapa 3: disciplinas', () {
    Future<void> capturar(
      WidgetTester tester,
      String rota,
      String nome, {
      Future<void> Function(WidgetTester tester)? preparar,
    }) => _capturar(tester, rota, nome, extra: quizPng(), preparar: preparar);

    testWidgets(
      'Outras',
      (tester) => capturar(tester, Rotas.disciplinas, 'Outras'),
    );

    testWidgets(
      'Percebe_mat',
      (tester) => capturar(tester, Rotas.percebe('mat'), 'Percebe_mat'),
    );

    testWidgets(
      'Percebe_art',
      (tester) => capturar(tester, Rotas.percebe('art'), 'Percebe_art'),
    );

    for (final id in Disciplina.idsFluxo.keys) {
      testWidgets(
        'Experimenta_$id',
        (tester) => capturar(tester, Rotas.experimenta(id), 'Experimenta_$id'),
      );
    }

    testWidgets(
      'Experimenta_certa',
      (tester) => capturar(
        tester,
        Rotas.experimenta('mat'),
        'Experimenta_certa',
        preparar: (tester) => tester.tap(find.text('25')),
      ),
    );

    testWidgets(
      'Experimenta_errada',
      (tester) => capturar(
        tester,
        Rotas.experimenta('mat'),
        'Experimenta_errada',
        preparar: (tester) => tester.tap(find.text('12')),
      ),
    );

    testWidgets(
      'D_his',
      (tester) => capturar(tester, Rotas.disciplina('his'), 'D_his'),
    );

    testWidgets(
      'D_geo',
      (tester) => capturar(tester, Rotas.disciplina('geo'), 'D_geo'),
    );

    testWidgets(
      'Q_his',
      (tester) => capturar(tester, Rotas.jogoDisciplina('his'), 'Q_his'),
    );

    // Os HTML não desenham a correcção: depois de «Verificar» com a errada.
    testWidgets(
      'Q_his depois de verificar',
      (tester) => capturar(
        tester,
        Rotas.jogoDisciplina('his'),
        'Q_his_verificada',
        preparar: (tester) async {
          await _tocar(tester, '1970');
          await _tocar(tester, 'Verificar');
        },
      ),
    );

    // O fim da ronda (não desenhado nos HTML): 10 respostas, 3 certas.
    testWidgets(
      'Fim da ronda',
      (tester) => capturar(
        tester,
        Rotas.jogoDisciplina('his'),
        'Q_his_fim',
        preparar: (tester) async {
          for (var i = 0; i < 10; i++) {
            await _tocar(tester, i < 3 ? '1962' : '1959');
            await _tocar(tester, 'Verificar');
            await _tocar(tester, 'Continuar');
          }
        },
      ),
    );

    for (final (modo, nome) in [
      ('bandeira', 'GeoBandeira'),
      ('escolhe', 'GeoEscolhe'),
      ('mapa', 'GeoMapa'),
      ('cultura', 'GeoCultura'),
    ]) {
      testWidgets(
        nome,
        (tester) => capturar(tester, Rotas.jogoGeo(modo), nome),
      );
    }

    testWidgets(
      'GeoEscolhe depois de verificar',
      (tester) => capturar(
        tester,
        Rotas.jogoGeo('escolhe'),
        'GeoEscolhe_verificada',
        preparar: (tester) async {
          await tester.tap(find.bySemanticsLabel('Ruanda'));
          await esperar(tester);
          await _tocar(tester, 'Verificar');
        },
      ),
    );
  });
}
