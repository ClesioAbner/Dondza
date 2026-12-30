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
import 'package:dondza/features/mundo/widgets/capa_volta.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_mundo.dart';
import '../support/pacote_por_rever.dart';
import '../support/responder_lugar.dart';
import '../support/sessao.dart';

/// Volta ao mundo (secção 9): capa → entrada → lugar → 6 perguntas →
/// «Faltam», lugar feito ou Carimbado; as dicas, as listas, o mapa e o
/// passaporte.
void main() {
  setUpAll(loadAppFonts);

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    Set<String> feitos = const {},
    Set<String> certas = const {},
    DicasDoDia? dicas,
    CapaTeste capa = CapaTeste.vista,
    RepositorioMundoLocal? repositorio,
    bool esperar = true,
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(),
        ...comVolta(
          feitos: feitos,
          certas: certas,
          dicas: dicas,
          capa: capa,
          repositorio: repositorio,
        ),
      ],
    );
    if (esperar) await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

  Future<void> responder(
    WidgetTester tester,
    String lugar, {
    required bool certa,
  }) => responderLugar(tester, lugar, certa: certa);

  group('capa', () {
    testWidgets('a primeira vez fica 3 s, ou até «Embarcar»', (tester) async {
      final repo = RepositorioMundoLocal(null, null, false);
      await abrir(
        tester,
        Rotas.mundo,
        capa: CapaTeste.primeira,
        repositorio: repo,
      );
      expect(find.byType(CapaVolta), findsOneWidget);
      expect(find.text('Vamos juntos nessa viagem, bro.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(CapaVolta), findsOneWidget);

      await tocar(tester, 'Embarcar');
      expect(find.byType(CapaVolta), findsNothing);
      expect(repo.embarcou, isTrue);
      expect(find.text('0 de 18 lugares'), findsOneWidget);
      expect(find.text('A seguir: Ponte Maputo-Katembe'), findsOneWidget);
      expect(find.text('Mapa'), findsOneWidget);
      expect(find.text('Passaporte'), findsOneWidget);
    });

    testWidgets('a primeira vez, sem «Embarcar», segue sozinha em 3 s', (
      tester,
    ) async {
      final repo = RepositorioMundoLocal(null, null, false);
      await abrir(
        tester,
        Rotas.mundo,
        capa: CapaTeste.primeiraSozinha,
        repositorio: repo,
        esperar: false,
      );
      expect(find.byType(CapaVolta), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2900));
      expect(find.byType(CapaVolta), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 150));
      await settleImages(tester);
      expect(find.byType(CapaVolta), findsNothing);
      expect(repo.embarcou, isTrue);
    });

    testWidgets('depois, segue sozinha em 900 ms; um toque salta-a', (
      tester,
    ) async {
      await abrir(tester, Rotas.mundo, capa: CapaTeste.depois, esperar: false);
      expect(find.byType(CapaVolta), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 950));
      await settleImages(tester);
      expect(find.byType(CapaVolta), findsNothing);
      expect(find.byType(EcraVoltaAoMundo), findsOneWidget);
    });

    testWidgets('um toque na capa salta-a', (tester) async {
      await abrir(tester, Rotas.mundo, capa: CapaTeste.depois, esperar: false);
      await tester.tap(find.text('Vamos juntos nessa viagem, bro.'));
      await settleImages(tester);
      expect(find.byType(CapaVolta), findsNothing);
    });
  });

  testWidgets('primeiro lugar: Volta ao mundo → Ponte → 6 perguntas', (
    tester,
  ) async {
    await abrir(tester, Rotas.mundo);
    await tocar(tester, 'Continuar');
    expect(find.byType(EcraLugar), findsOneWidget);
    expect(find.text('Ponte Maputo-Katembe'), findsOneWidget);
    // A licença pede o crédito.
    expect(find.text('Foto: Jcornelius, CC BY-SA 4.0'), findsOneWidget);

    await tocar(tester, 'Responder a 6 perguntas');
    expect(find.byType(EcraPerguntasLugar), findsOneWidget);
    expect(find.text('Que lugar é este?'), findsOneWidget);
    expect(find.bySemanticsLabel('Pergunta 1 de 6'), findsOneWidget);
    // Na «perto», a fotografia não diz o nome do lugar.
    expect(find.bySemanticsLabel('Um bocado de uma fotografia'), findsOne);
    expect(
      find.bySemanticsLabel('Fotografia de Ponte Maputo-Katembe'),
      findsNothing,
    );
  });

  testWidgets('sem licença que o peça, a fotografia não leva crédito', (
    tester,
  ) async {
    await abrir(tester, Rotas.lugar('catedral'));
    expect(find.textContaining('Foto:'), findsNothing);
  });

  testWidgets('6 certas: lugar feito e «Continuar» abre o seguinte', (
    tester,
  ) async {
    await abrir(tester, Rotas.perguntasLugar('ponte'));
    for (var i = 0; i < 6; i++) {
      await responder(tester, 'ponte', certa: true);
    }
    expect(find.text('6 de 6 certas'), findsOneWidget);
    expect(
      find.text('Faltam 4 lugares para o carimbo de Maputo.'),
      findsOneWidget,
    );
    expect(find.text('Catedral de Maputo'), findsOneWidget);
    final volta = contentor(tester).read(voltaProvider).value!;
    expect(volta.feito(volta.lugar('ponte')!), isTrue);
    expect(volta.carimbos, isEmpty);

    await tocar(tester, 'Continuar');
    expect(find.byType(EcraLugar), findsOneWidget);
    expect(find.text('Catedral de Maputo'), findsOneWidget);
  });

  testWidgets('2 erradas: «Faltam 2.» e voltam até estarem certas', (
    tester,
  ) async {
    await abrir(tester, Rotas.perguntasLugar('ponte'));
    for (var i = 0; i < 6; i++) {
      await responder(tester, 'ponte', certa: i != 1 && i != 3);
    }
    expect(find.text('Faltam 2.'), findsOneWidget);
    expect(
      find.text('Acertaste 4 de 6.\nEstas duas voltam agora.'),
      findsOneWidget,
    );
    expect(find.text('4 de 30 certas'), findsOneWidget);
    expect(find.text('Com as 30, vem o carimbo.'), findsOneWidget);

    await tocar(tester, 'Tentar outra vez');
    expect(find.bySemanticsLabel('Pergunta 1 de 2'), findsOneWidget);
    await responder(tester, 'ponte', certa: false);
    await responder(tester, 'ponte', certa: true);
    expect(find.text('Falta 1.'), findsOneWidget);
    expect(find.text('Acertaste 1 de 2.\nEsta volta agora.'), findsOneWidget);

    await tocar(tester, 'Tentar outra vez');
    await responder(tester, 'ponte', certa: true);
    expect(find.text('6 de 6 certas'), findsOneWidget);
  });

  testWidgets('a última de Maputo: Carimbado e o passaporte', (tester) async {
    await abrir(
      tester,
      Rotas.perguntasLugar('fortaleza'),
      feitos: quatroFeitos,
    );
    for (var i = 0; i < 6; i++) {
      await responder(tester, 'fortaleza', certa: true);
    }
    expect(find.text('Carimbado!'), findsOneWidget);
    expect(find.bySemanticsLabel('Carimbo de Maputo'), findsOneWidget);
    expect(find.text('Já conheces Maputo.'), findsOneWidget);
    expect(find.text('5 lugares, 30 perguntas certas.'), findsOneWidget);
    expect(
      find.text(
        'Agora o Sul: Ponta do Ouro, Praia do Bilene, Praia do Tofo e '
        'Bazaruto.',
      ),
      findsOneWidget,
    );
    expect(contentor(tester).read(voltaProvider).value!.carimbos.keys, [
      'maputo',
    ]);

    await tocar(tester, 'Ver o passaporte');
    expect(find.byType(EcraPassaporte), findsOneWidget);
    expect(find.text('1 de 8 carimbos'), findsOneWidget);
  });

  testWidgets('sair a meio guarda as certas; o lugar diz quantas faltam', (
    tester,
  ) async {
    await abrir(tester, Rotas.lugar('ponte'));
    await tocar(tester, 'Responder a 6 perguntas');
    await responder(tester, 'ponte', certa: true);
    await responder(tester, 'ponte', certa: false);
    await responder(tester, 'ponte', certa: true);

    await tester.tap(find.bySemanticsLabel('Sair'));
    await settleImages(tester);
    expect(find.byType(EcraLugar), findsOneWidget);
    expect(find.text('Faltam 4 perguntas'), findsOneWidget);

    await tocar(tester, 'Faltam 4 perguntas');
    expect(find.bySemanticsLabel('Pergunta 1 de 4'), findsOneWidget);
    expect(find.text(perguntasDe('ponte')[1].pergunta), findsOneWidget);
  });

  group('dicas', () {
    testWidgets('a dica só aparece quando se pede, e gasta uma', (
      tester,
    ) async {
      await abrir(tester, Rotas.perguntasLugar('ponte'));
      final dica = perguntasDe('ponte').first.dica;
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
      expect(find.text(perguntasDe('ponte').first.dica), findsNothing);
    });
  });

  group('o cartão nas Disciplinas', () {
    testWidgets('conta nova: «Começa em Moçambique»', (tester) async {
      await abrir(tester, Rotas.disciplinas);
      expect(find.text('Começa em Moçambique'), findsOneWidget);
      await tocar(tester, 'Volta ao mundo');
      expect(find.byType(EcraVoltaAoMundo), findsOneWidget);
    });

    testWidgets('a meio: «A seguir: …»', (tester) async {
      await abrir(tester, Rotas.disciplinas, feitos: {'ponte'});
      expect(find.text('A seguir: Catedral de Maputo'), findsOneWidget);
    });

    testWidgets('tudo feito: «Já conheces os 34 lugares»', (tester) async {
      await abrir(tester, Rotas.disciplinas, feitos: todosOsLugares.toSet());
      expect(find.text('Já conheces os 34 lugares'), findsOneWidget);
    });
  });

  group('listas, mapa e passaporte', () {
    testWidgets('Moçambique abre na zona do lugar a seguir', (tester) async {
      await abrir(tester, Rotas.listaMundo('mocambique'), feitos: quatroFeitos);
      expect(find.byType(EcraListaLugares), findsOneWidget);
      expect(find.text('Falta 1 lugar para o carimbo'), findsOneWidget);
      expect(find.text('24 de 30 perguntas certas'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Fortaleza de Maputo, Maputo Cidade, a seguir'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Ponte Maputo-Katembe, Maputo Cidade, feito'),
        findsOneWidget,
      );
      expect(find.text('Continuar'), findsOneWidget);

      await tocar(tester, 'Sul');
      expect(find.text('4 lugares, um carimbo'), findsOneWidget);
      expect(find.text('0 de 24 perguntas certas'), findsOneWidget);
      expect(find.text('Começar'), findsOneWidget);

      await tocar(tester, 'Mapa');
      expect(find.byType(EcraMapa), findsOneWidget);
      expect(find.text('4 de 18 lugares'), findsOneWidget);
      expect(find.text('A seguir'), findsOneWidget);
      expect(find.text('Fortaleza de Maputo'), findsOneWidget);
    });

    testWidgets('um continente: «Resto do mundo» com as suas zonas', (
      tester,
    ) async {
      await abrir(tester, Rotas.listaMundo('asia'));
      expect(find.text('Resto do mundo'), findsOneWidget);
      expect(find.text('Monte Fuji'), findsOneWidget);
      expect(find.text('4 lugares, um carimbo'), findsOneWidget);
      await tocar(tester, 'Começar');
      expect(find.byType(EcraLugar), findsOneWidget);
      expect(find.text('Monte Fuji'), findsOneWidget);
    });

    testWidgets('no mapa, as línguas sem palavra mostram só o nome', (
      tester,
    ) async {
      await abrir(tester, Rotas.mapaMundo);
      await tocar(tester, 'Línguas');
      expect(find.text('4 de 18 lugares'), findsNothing);
      expect(find.text('Obrigado, em Xichangana'), findsOneWidget);
      expect(find.text('Khanimambo'), findsOneWidget);

      await tocar(tester, 'Ciyao');
      expect(find.textContaining('Obrigado'), findsNothing);
      expect(find.text('Ciyao'), findsNWidgets(2));
    });

    testWidgets('passaporte vazio: 8 por ganhar', (tester) async {
      await abrir(tester, Rotas.passaporte);
      expect(find.text('0 de 8 carimbos'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Carimbo de Norte, por ganhar'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Carimbo de América, por ganhar'),
        findsOneWidget,
      );
    });

    testWidgets('passaporte com Maputo; tocar abre a zona', (tester) async {
      await abrir(
        tester,
        Rotas.passaporte,
        feitos: lugaresDaZona('maputo').toSet(),
      );
      expect(find.text('1 de 8 carimbos'), findsOneWidget);
      expect(find.bySemanticsLabel('Carimbo de Maputo'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Carimbo de Sul, por ganhar'));
      await settleImages(tester);
      expect(find.byType(EcraListaLugares), findsOneWidget);
      expect(find.text('4 lugares, um carimbo'), findsOneWidget);
    });
  });

  testWidgets('em produção, as zonas revistas aparecem', (tester) async {
    await abrir(
      tester,
      Rotas.mundo,
      repositorio: RepositorioMundoLocal(null, null, true),
    );
    expect(find.text('Os lugares vêm a caminho'), findsNothing);
  });

  testWidgets('Volta ao mundo sem lugares revistos', (tester) async {
    // Em produção só se mostram as zonas revistas: aqui, nenhuma.
    await abrir(
      tester,
      Rotas.mundo,
      repositorio: RepositorioMundoLocal(null, PacotePorRever(), true),
    );
    expect(find.text('Os lugares vêm a caminho'), findsOneWidget);
  });
}
