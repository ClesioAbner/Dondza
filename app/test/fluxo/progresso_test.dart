import 'dart:io';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/aprender/percebe_screen.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/domain/numeros_perfil.dart';
import 'package:dondza/features/progresso/domain/boletim.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:dondza/features/progresso/domain/viagem.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// Progresso: os números do período, a viagem de Maputo a Pemba, as
/// barras e o boletim, em cartões como os do Perfil.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  const rota = rotaMocambique;

  group('a viagem', () {
    Viagem com(int xp) => Viagem(xp: xp);

    test('0 XP: por começar, em Maputo', () {
      final v = com(0);
      expect(v.porComecar, isTrue);
      expect(v.actual.cidade, 'Maputo');
      expect(v.textoFalta, 'Faltam 150 XP para Xai-Xai');
    });

    test('149 XP: ainda em Maputo, a 1 XP', () {
      final v = com(149);
      expect(v.porComecar, isFalse);
      expect(v.actual.cidade, 'Maputo');
      expect(v.textoFalta, 'Falta 1 XP para Xai-Xai');
      expect(v.conquistada(0), isFalse);
    });

    test('150 XP: chega a Xai-Xai e Maputo fica conquistada', () {
      final v = com(150);
      expect(v.actual.cidade, 'Xai-Xai');
      expect(v.conquistada(0), isTrue);
      expect(v.fraccao, 0);
    });

    test('520 XP: na Beira, a 80 XP de Chimoio', () {
      final v = com(520);
      expect(v.actual.cidade, 'Beira');
      expect(v.descricao, 'Estás na Beira, faltam 80 XP para Chimoio');
      expect(v.fraccao, closeTo(70 / 150, 1e-9));
    });

    test('600 XP: Chimoio', () {
      expect(com(600).actual.cidade, 'Chimoio');
      expect(com(600).descricao, startsWith('Estás em Chimoio'));
    });

    test('1350 XP: Pemba, falta a última etapa', () {
      final v = com(1350);
      expect(v.actual.cidade, 'Pemba');
      expect(v.seguinte, isNull);
      expect(v.completa, isFalse);
      expect(v.textoFalta, 'Faltam 150 XP para acabar a viagem');
    });

    test('5000 XP: viagem completa, tudo conquistado', () {
      final v = com(5000);
      expect(v.completa, isTrue);
      expect(v.actual.cidade, 'Pemba');
      expect(v.fraccao, 1);
      expect(
        [for (var i = 0; i < rota.length; i++) v.conquistada(i)],
        [for (final _ in rota) true],
      );
    });

    test('cada etapa custa a constante, de Maputo a Pemba', () {
      expect(rota.first.cidade, 'Maputo');
      expect(rota.last.cidade, 'Pemba');
      for (final (i, paragem) in rota.indexed) {
        expect(paragem.xpParaChegar, i * RegrasViagem.xpPorEtapa);
      }
      expect(com(-5).xp, 0);
    });

    test('uma capital por província, sem repetir', () {
      expect(rota, hasLength(10));
      expect({for (final p in rota) p.provincia}, hasLength(10));
      expect([for (final p in rota) p.ordem], List.generate(10, (i) => i + 1));
    });
  });

  group('o boletim', () {
    final hoje = DateTime(2026, 12, 20);
    DiaEstudo dia(DateTime quando, Map<String, Contagem> disciplinas) =>
        DiaEstudo(
          dia: quando,
          respostas: 0,
          certas: 0,
          disciplinas: disciplinas,
        );

    test('nota = certas ÷ respondidas × 20, arredondada; da melhor à pior', () {
      final boletim = Boletim.de([
        dia(DateTime(2026, 12, 3), const {
          'mat': Contagem(respostas: 120, certas: 108),
          'por': Contagem(respostas: 60, certas: 27),
        }),
        dia(DateTime(2026, 12, 9), const {
          'fis': Contagem(respostas: 60, certas: 42),
        }),
      ], hoje: hoje)!;
      expect([for (final n in boletim.notas) n.nota], [18, 14, 9]);
      expect(boletim.media, 14);
      expect(boletim.carimbo, Carimbo.bom);
      expect(boletim.maisFraca.disciplina, 'por');
      expect(boletim.subtitulo, 'Dezembro, de 0 a 20');
      expect(boletim.notas.last.positiva, isFalse);
    });

    test('só disciplinas com 10 respostas este mês; sem nenhuma, nada', () {
      expect(
        Boletim.de([
          dia(DateTime(2026, 12, 3), const {
            'mat': Contagem(respostas: 9, certas: 9),
          }),
          dia(DateTime(2026, 11, 28), const {
            'fis': Contagem(respostas: 40, certas: 30),
          }),
        ], hoje: hoje),
        isNull,
      );
      // As respostas do mês somam-se entre dias.
      final somado = Boletim.de([
        dia(DateTime(2026, 12, 1), const {
          'mat': Contagem(respostas: 5, certas: 5),
        }),
        dia(DateTime(2026, 12, 2), const {
          'mat': Contagem(respostas: 5, certas: 4),
        }),
      ], hoje: hoje)!;
      expect(somado.notas.single.nota, 18);
    });

    test('os carimbos e os seus limites', () {
      expect(Carimbo.de(20), Carimbo.muitoBom);
      expect(Carimbo.de(17), Carimbo.muitoBom);
      expect(Carimbo.de(16), Carimbo.bom);
      expect(Carimbo.de(14), Carimbo.bom);
      expect(Carimbo.de(13), Carimbo.suficiente);
      expect(Carimbo.de(10), Carimbo.suficiente);
      expect(Carimbo.de(9), isNull);
    });

    test('a frase do Dondo segue o nome', () {
      expect(
        pedidoDeAjuda('por', 'Português'),
        'O Português está a pedir ajuda. Vamos?',
      );
      expect(pedidoDeAjuda('fis', 'Física'), startsWith('A Física está'));
      expect(
        pedidoDeAjuda('art', 'Artistas de Moçambique'),
        startsWith('Os Artistas de Moçambique estão'),
      );
    });
  });

  group('o ecrã', () {
    Future<void> abrir(
      WidgetTester tester, {
      List<Override> mais = const [],
    }) async {
      await pumpDondza(
        tester,
        Rotas.progresso,
        overrides: [...sessao(), ...quizPng(), ...mais],
      );
      await settleImages(tester);
    }

    testWidgets('com 520 XP: o mapa, a Beira e os lápis', (tester) async {
      final semantica = tester.ensureSemantics();
      await abrir(
        tester,
        mais: [...comXp(520), ...comRegisto(registoExemplo())],
      );
      expect(
        find.bySemanticsLabel('Estás na Beira, faltam 80 XP para Chimoio'),
        findsOneWidget,
      );
      expect(find.text('Beira'), findsOneWidget);
      expect(find.text('Faltam 80 XP para Chimoio'), findsOneWidget);
      expect(find.text('Chegaste à'), findsOneWidget);
      // A cidade actual não leva nome no mapa; as outras levam.
      expect(find.text('Chimoio'), findsOneWidget);
      expect(find.text('Pemba'), findsOneWidget);
      expect(find.text('84 perguntas esta semana'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Hoje, domingo: 16 perguntas'),
        findsOneWidget,
      );
      // Sem respostas por disciplina, o boletim esconde-se.
      expect(find.text('Boletim'), findsNothing);
      semantica.dispose();
    });

    testWidgets('«30 dias»: um lápis por semana', (tester) async {
      final semantica = tester.ensureSemantics();
      await abrir(tester, mais: comRegisto(registoExemplo()));
      await tester.ensureVisible(find.text('30 dias'));
      await tester.tap(find.text('30 dias'));
      await settleImages(tester);
      expect(find.textContaining('perguntas em 30 dias'), findsOneWidget);
      expect(find.text('S4'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Esta semana: ')), findsOneWidget);
      await tester.tap(find.text('7 dias'));
      await settleImages(tester);
      expect(find.text('84 perguntas esta semana'), findsOneWidget);
      semantica.dispose();
    });

    testWidgets('o boletim, o carimbo e o Dondo a sugerir a mais fraca', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      await abrir(tester, mais: comRegisto(registoBoletim()));
      expect(find.text('Boletim'), findsOneWidget);
      expect(find.text('Dezembro, de 0 a 20'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Matemática: 18 em 20, 108 certas de 120'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Média: 14 em 20'), findsOneWidget);
      expect(find.bySemanticsLabel('Carimbo: Bom'), findsOneWidget);
      expect(
        find.text('O Português está a pedir ajuda. Vamos?'),
        findsOneWidget,
      );
      final botao = find.text('Marrar Português');
      await tester.ensureVisible(botao);
      await tester.tap(botao);
      await settleImages(tester);
      expect(find.byType(EcraPercebe), findsOneWidget);
      expect(find.text('Português'), findsWidgets);
      semantica.dispose();
    });

    testWidgets('conta nova: a viagem por começar e «Partir»', (tester) async {
      await abrir(tester, mais: comXp(0));
      expect(find.text('A viagem começa em Maputo'), findsOneWidget);
      expect(
        find.text('Cada 150 XP abre uma província, até Pemba.'),
        findsOneWidget,
      );
      expect(find.textContaining('esta semana'), findsNothing);
      expect(find.text('Boletim'), findsNothing);
      await tester.tap(find.text('Partir'));
      await settleImages(tester);
      expect(find.byType(EcraPercebe), findsOneWidget);
      expect(find.text('Matemática'), findsOneWidget);
    });

    testWidgets('com a viagem completa', (tester) async {
      final semantica = tester.ensureSemantics();
      await abrir(tester, mais: comXp(5000));
      expect(find.text('Viagem completa!'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^Viagem completa')), findsWidgets);
      semantica.dispose();
    });

    testWidgets('sem rede: «Tentar outra vez» volta a pedir o XP', (
      tester,
    ) async {
      final numeros = _NumerosSemRede();
      await abrir(
        tester,
        mais: [repositorioNumerosProvider.overrideWithValue(numeros)],
      );
      expect(find.text('Tentar outra vez'), findsOneWidget);
      numeros.semRede = false;
      await tester.tap(find.text('Tentar outra vez'));
      await settleImages(tester);
      expect(find.text('Beira'), findsOneWidget);
    });

    for (final xp in [0, 520]) {
      testWidgets('$xp XP a 360×640 com letra a 130 %', (tester) async {
        await abrir(
          tester,
          mais: [...comXp(xp), ...comRegisto(registoBoletim())],
        );
        tester.view.physicalSize = const Size(360, 640) * 3;
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await settleImages(tester);
        expect(tester.takeException(), isNull);
        if (xp == 0) {
          expect(
            tester.getRect(find.text('Partir')).bottom,
            lessThanOrEqualTo(640),
          );
        }
      });
    }
  });
}

/// Sem rede até se mandar o contrário.
class _NumerosSemRede implements RepositorioNumeros {
  var semRede = true;

  @override
  Future<NumerosPerfil> ler() async {
    if (semRede) throw const SocketException('Sem rede');
    return const NumerosPerfil(
      diasSeguidos: 0,
      xp: 520,
      lugarLiga: 1,
      medalhas: [],
    );
  }
}
