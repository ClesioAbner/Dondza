import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/mundo/data/repositorio_mundo.dart';
import 'package:dondza/features/mundo/domain/dicas.dart';
import 'package:dondza/features/mundo/lista_lugares_screen.dart';
import 'package:dondza/features/mundo/lugar_screen.dart';
import 'package:dondza/features/mundo/mapa_screen.dart';
import 'package:dondza/features/mundo/passaporte_screen.dart';
import 'package:dondza/features/mundo/perguntas_lugar_screen.dart';
import 'package:dondza/features/mundo/volta_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_mundo.dart';
import '../support/sessao.dart';

/// Volta ao mundo (secção 9): entrada → lugar → 5 perguntas → Carimbado,
/// as dicas, as listas, o mapa e o passaporte.
void main() {
  setUpAll(loadAppFonts);

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    Set<String> feitos = const {},
    Set<String> carimbos = const {},
    DicasDoDia? dicas,
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(),
        ...comVolta(feitos: feitos, carimbos: carimbos, dicas: dicas),
      ],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  /// Responde às 5 perguntas de [id]: as primeiras [certas] bem, o resto
  /// mal.
  Future<void> responder(WidgetTester tester, String id, int certas) async {
    for (final (i, r) in respostas(id).indexed) {
      expect(find.text(r.pergunta), findsOneWidget);
      await tocar(tester, i < certas ? r.certa : r.errada);
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
    }
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  testWidgets('primeiro lugar: Volta ao mundo → Ponte', (tester) async {
    // Nas Disciplinas, a entrada só volta na fase 2.
    await abrir(tester, Rotas.mundo);
    expect(find.byType(EcraVoltaAoMundo), findsOneWidget);
    expect(find.text('0 de 18 lugares'), findsOneWidget);
    expect(find.text('A seguir: Ponte Maputo-Katembe'), findsOneWidget);

    await tocar(tester, 'Continuar');
    expect(find.byType(EcraLugar), findsOneWidget);
    expect(find.text('Ponte Maputo-Katembe'), findsOneWidget);

    await tocar(tester, 'Responder a 5 perguntas');
    expect(find.byType(EcraPerguntasLugar), findsOneWidget);
    // A primeira é sempre «Que lugar é este?», sem o nome no título.
    expect(find.text('Que lugar é este?'), findsOneWidget);
    expect(find.bySemanticsLabel('Pergunta 1 de 5'), findsOneWidget);
  });

  testWidgets('3 certas: Carimbado e «Continuar» abre o seguinte', (
    tester,
  ) async {
    await abrir(tester, Rotas.perguntasLugar('ponte'));
    await responder(tester, 'ponte', 3);

    expect(find.text('Carimbado!'), findsOneWidget);
    expect(
      find.text(
        'Acertaste 3 de 5. O carimbo de Maputo Cidade já está no teu '
        'passaporte.',
      ),
      findsOneWidget,
    );
    expect(find.text('1 de 18'), findsOneWidget);
    expect(find.text('Catedral de Maputo'), findsOneWidget);
    final volta = contentor(tester).read(voltaProvider).value!;
    expect(volta.feitos, {'ponte'});
    expect(volta.carimbos, {'mz:Maputo Cidade'});

    await tocar(tester, 'Continuar');
    expect(find.byType(EcraLugar), findsOneWidget);
    expect(find.text('Catedral de Maputo'), findsOneWidget);
  });

  testWidgets('2 certas: sem carimbo, «Ver o lugar outra vez»', (tester) async {
    await abrir(tester, Rotas.perguntasLugar('ponte'));
    await responder(tester, 'ponte', 2);

    expect(find.text('Quase!'), findsOneWidget);
    expect(find.textContaining('Acertaste 2 de 5.'), findsOneWidget);
    final volta = contentor(tester).read(voltaProvider).value!;
    expect(volta.feitos, isEmpty);
    expect(volta.carimbos, isEmpty);

    await tocar(tester, 'Ver o lugar outra vez');
    expect(find.byType(EcraLugar), findsOneWidget);
    expect(find.text('Ponte Maputo-Katembe'), findsOneWidget);
  });

  testWidgets('último de Moçambique: a seguir vem África', (tester) async {
    await abrir(
      tester,
      Rotas.perguntasLugar('meponda'),
      feitos: lugaresMocambique.take(17).toSet(),
    );
    await responder(tester, 'meponda', 5);
    expect(find.text('Carimbado!'), findsOneWidget);
    expect(find.text('18 de 18'), findsOneWidget);
    expect(find.text('Montanha da Mesa'), findsOneWidget);
  });

  testWidgets('todos feitos: a volta acaba no passaporte', (tester) async {
    final todos = {
      ...lugaresMocambique,
      'mesa', 'zanzibar', 'gize', 'tsavo', //
      'coliseu', 'eiffel', 'belem', 'bigben', //
      'fuji', 'muralha', 'petra', 'taj', //
      'machu', 'cristo', 'liberdade', 'chichen',
    };
    await abrir(tester, Rotas.mundo, feitos: todos);
    expect(find.text('Deste a volta ao mundo!'), findsOneWidget);
    await tocar(tester, 'Ver o passaporte');
    expect(find.byType(EcraPassaporte), findsOneWidget);
  });

  testWidgets('em Disciplinas, com tudo feito: «Já conheces os 34 lugares»', (
    tester,
  ) async {
    final todos = {
      ...lugaresMocambique,
      'mesa', 'zanzibar', 'gize', 'tsavo', //
      'coliseu', 'eiffel', 'belem', 'bigben', //
      'fuji', 'muralha', 'petra', 'taj', //
      'machu', 'cristo', 'liberdade', 'chichen',
    };
    await abrir(tester, Rotas.disciplinas, feitos: todos);
    expect(find.text('Já conheces os 34 lugares'), findsOneWidget);
    await tocar(tester, 'Volta ao mundo');
    expect(find.text('Deste a volta ao mundo!'), findsOneWidget);
  });

  testWidgets('sair a meio e voltar recomeça as perguntas', (tester) async {
    await abrir(tester, Rotas.lugar('ponte'));
    await tocar(tester, 'Responder a 5 perguntas');
    final r = respostas('ponte');
    for (final resposta in r.take(2)) {
      await tocar(tester, resposta.certa);
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
    }
    expect(find.text(r[2].pergunta), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Sair'));
    await settleImages(tester);
    expect(find.byType(EcraLugar), findsOneWidget);

    await tocar(tester, 'Responder a 5 perguntas');
    expect(find.text(r.first.pergunta), findsOneWidget);
    expect(find.bySemanticsLabel('Pergunta 1 de 5'), findsOneWidget);
    // Nada ficou guardado a meio.
    expect(contentor(tester).read(voltaProvider).value!.feitos, isEmpty);
  });

  group('dicas', () {
    testWidgets('a dica só aparece quando se pede, e gasta uma', (
      tester,
    ) async {
      await abrir(tester, Rotas.perguntasLugar('ponte'));
      final dica = respostas('ponte').first.dica;
      expect(find.text(dica), findsNothing);

      await tester.tap(find.bySemanticsLabel('Dica, faltam 3 hoje'));
      await settleImages(tester);
      expect(find.text(dica), findsOneWidget);
      expect(find.bySemanticsLabel('Dica, faltam 2 hoje'), findsOneWidget);

      // Pedir a mesma outra vez não gasta.
      await tester.tap(find.bySemanticsLabel('Dica, faltam 2 hoje'));
      await settleImages(tester);
      expect(find.bySemanticsLabel('Dica, faltam 2 hoje'), findsOneWidget);
    });

    testWidgets('sem dicas, o botão diz «Amanhã há mais»', (tester) async {
      await abrir(
        tester,
        Rotas.perguntasLugar('ponte'),
        dicas: DicasDoDia(
          dia: DicasDoDia.diaEmMaputo(agoraTeste),
          pedidas: const {'a-1': 'x', 'b-1': 'y', 'c-1': 'z'},
        ),
      );
      expect(find.text('Amanhã há mais'), findsOneWidget);
      await tester.tap(find.text('Amanhã há mais'));
      await settleImages(tester);
      expect(find.text(respostas('ponte').first.dica), findsNothing);
    });
  });

  group('listas, mapa e passaporte', () {
    testWidgets('a lista de Moçambique abre no separador do lugar a seguir', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.listaMundo('mocambique'),
        feitos: catorzeFeitos,
      );
      expect(find.byType(EcraListaLugares), findsOneWidget);
      expect(
        find.bySemanticsLabel('Ilha de Moçambique, Nampula, a seguir'),
        findsOneWidget,
      );
      expect(find.text('Meponda'), findsOneWidget);

      await tocar(tester, 'Maputo');
      expect(
        find.bySemanticsLabel('Ponte Maputo-Katembe, Maputo Cidade, feito'),
        findsOneWidget,
      );

      await tocar(tester, 'Mapa');
      expect(find.byType(EcraMapa), findsOneWidget);
      // Os cinco lugares da cidade de Maputo são um só ponto.
      expect(find.bySemanticsLabel('Maputo, feito'), findsOneWidget);
      expect(find.text('A seguir'), findsOneWidget);
    });

    testWidgets('no mapa, as línguas sem palavra mostram só o nome', (
      tester,
    ) async {
      await abrir(tester, Rotas.mapaMundo);
      await tocar(tester, 'Línguas');
      expect(find.text('Obrigado, em Xichangana'), findsOneWidget);
      expect(find.text('Khanimambo'), findsOneWidget);

      await tocar(tester, 'Ciyao');
      expect(find.textContaining('Obrigado'), findsNothing);
      expect(find.text('Ciyao'), findsNWidgets(2));
    });

    testWidgets('passaporte vazio', (tester) async {
      await abrir(tester, Rotas.passaporte);
      expect(find.text('0 de 11 províncias'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Carimbo de Niassa, por ganhar'),
        findsOneWidget,
      );
      await tocar(tester, 'Mundo');
      expect(find.textContaining(RegExp(r'^0 de \d+ países$')), findsOneWidget);
    });

    testWidgets('passaporte com carimbos (cada um conta uma vez)', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.passaporte,
        feitos: catorzeFeitos,
        carimbos: carimbosCatorze,
      );
      expect(find.text('8 de 11 províncias'), findsOneWidget);
      expect(find.bySemanticsLabel('Carimbo de Gaza'), findsOneWidget);
      await tocar(tester, 'Mundo');
      expect(find.textContaining(RegExp(r'^7 de \d+ países$')), findsOneWidget);
      expect(find.bySemanticsLabel('Carimbo de Quénia'), findsOneWidget);
    });
  });

  testWidgets('Volta ao mundo sem lugares revistos', (tester) async {
    await pumpDondza(
      tester,
      Rotas.mundo,
      overrides: [
        ...sessao(),
        // Em produção só se mostram os revistos: ainda não há nenhum.
        ...comVolta(repositorio: RepositorioMundoLocal(null, null, true)),
      ],
    );
    await settleImages(tester);
    expect(find.text('Os lugares vêm a caminho'), findsOneWidget);
  });
}
