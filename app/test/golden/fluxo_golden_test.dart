// Capturas dos ecrãs do fluxo novo, para comparar com
// o PNG do design com o mesmo ID (393 × 852, com 40 dp de
// barra de estado e 20 dp de barra de gestos).
import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/entrada/entrada_dondza.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show EditableText, FocusManager;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_caminho.dart';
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

/// Responde às duas primeiras perguntas da Marra: o PNG mostra a 3.ª.
Future<void> _ateAPergunta3(WidgetTester tester) async {
  for (var i = 0; i < 2; i++) {
    await _tocar(tester, 'x = 4');
    await _tocar(tester, 'Verificar');
    await _tocar(tester, 'Continuar');
  }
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
        extra: [
          ...quizPng(),
          ...caminhoMat(progressoAte(NivelTrilha.iniciante, 2)),
        ],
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
        extra: [
          ...quizPng(),
          ...caminhoMat(progressoAte(NivelTrilha.iniciante, 2)),
        ],
        preparar: (tester) async {
          await _ateAPergunta3(tester);
          await _tocar(tester, 'x = 6');
          await _tocar(tester, 'Verificar');
        },
      ),
    );
  });

  group('etapa 2: entrada', () {
    // Arranque: o nome inteiro no laranja, antes de a Capa se abrir por
    // dentro do «o» (`0-arranque`). Com as animações ligadas.
    testWidgets('Arranque', (tester) async {
      useDesignSurface(tester, bottomInset: _gestos);
      rootBundle.clear();
      await tester.pumpWidget(
        ProviderScope(
          overrides: sessao(perfil: null),
          child: const DondzaApp(),
        ),
      );
      // As letras (SVG) carregam fora do relógio falso.
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      // A última letra acaba de subir aos 985 ms.
      await tester.pump(const Duration(milliseconds: 1100));
      await expectScreen('Arranque');
      // Deixa a entrada acabar, para não ficarem relógios pendentes.
      await tester.pump(EntradaDondza.limite);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets(
      'Capa',
      (tester) => _capturar(tester, Rotas.capa, 'Capa', perfil: null),
    );
  });

  group('etapa 2: conta', () {
    // A folha «Cria a tua conta» por cima da Capa.
    testWidgets(
      'Conta',
      (tester) => _capturar(
        tester,
        Rotas.capa,
        'Conta',
        perfil: null,
        preparar: (tester) => _tocar(tester, 'Começar'),
      ),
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
          await _tocar(tester, 'Mandar código');
          await _escrever(tester, '481');
          // O PNG mostra «0:42».
          await tester.pump(const Duration(seconds: 12));
        },
      ),
    );

    testWidgets(
      'Nome',
      (tester) => _capturar(
        tester,
        Rotas.nome,
        'Nome',
        perfil: null,
        preparar: (tester) async {
          await _escrever(tester, 'Ayrton Macamo');
          FocusManager.instance.primaryFocus?.unfocus();
        },
      ),
    );
  });

  group('etapa 2: textos legais e classe', () {
    testWidgets(
      'Termos',
      (tester) => _capturar(tester, Rotas.termos, 'Termos', perfil: null),
    );

    // Uma conta nova não tem classe: o Perfil pede-a.
    testWidgets(
      'PerfilSemClasse',
      (tester) => _capturar(
        tester,
        Rotas.perfil,
        'PerfilSemClasse',
        perfil: const Perfil(nome: 'Tomás Cossa', email: 'tomas@gmail.com'),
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
