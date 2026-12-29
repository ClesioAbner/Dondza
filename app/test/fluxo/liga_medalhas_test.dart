import 'dart:async';

import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/definicoes/definicoes.dart';
import 'package:dondza/core/definicoes/repositorio_definicoes.dart';
import 'package:dondza/core/numeros.dart';
import 'package:dondza/features/liga/data/repositorio_liga.dart';
import 'package:dondza/features/liga/domain/classificacao.dart';
import 'package:dondza/features/perfil/apagar_conta_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_perfil.dart';
import '../support/sessao.dart';

/// Os ecrãs abertos do Perfil que o fluxo não desenha: Liga, Medalhas e
/// Privacidade e dados.
void main() {
  setUpAll(loadAppFonts);

  Future<void> abrir(
    WidgetTester tester,
    String rota, [
    List<Override> extra = const [],
  ]) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(perfil: ayrton),
        ...extra,
      ],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo.last);
    await tester.pump();
    await tester.tap(alvo.last);
    await esperar(tester);
    await settleImages(tester);
  }

  group('Numeros.milhares', () {
    test('separa os milhares com um espaço que não parte', () {
      expect(Numeros.milhares(870), '870');
      expect(Numeros.milhares(1420), '1\u00A0420');
      expect(Numeros.milhares(1234567), '1\u00A0234\u00A0567');
      expect(Numeros.milhares(-1500), '-1\u00A0500');
    });
  });

  group('Liga (dados)', () {
    Liga liga({int dias = 3, List<int> pontos = const [10, 30, 20]}) {
      return Liga.fromJson({
        'league': 'Liga Ouro',
        'nextLeague': 'Diamante',
        'endsInDays': dias,
        'promoted': 5,
        'className': '10.ª B',
        'rankings': {
          for (final ambito in Ambito.values)
            ambito.name: [
              for (final (i, p) in pontos.indexed) {'name': 'P$i', 'points': p},
            ],
        },
      });
    }

    test('a frase do cartão diz quando termina e quantos sobem', () {
      expect(
        liga().resumo,
        'Termina em 3 dias. Os 5 primeiros sobem para Diamante.',
      );
      expect(liga(dias: 1).resumo, startsWith('Termina amanhã.'));
      expect(liga(dias: 0).resumo, startsWith('Termina hoje.'));
    });

    test('a classificação fica ordenada por pontos', () {
      final lugares = liga().classificacoes[Ambito.liga]!;
      expect([for (final p in lugares) p.pontos], [30, 20, 10]);
    });
  });

  group('Liga', () {
    testWidgets('a linha da pessoa usa o nome do perfil, no 12.º lugar', (
      tester,
    ) async {
      await abrir(tester, Rotas.liga);
      expect(find.text('Liga Ouro'), findsOneWidget);
      expect(find.text('Sobem para Diamante'), findsOneWidget);
      // O mesmo lugar e o mesmo XP do Perfil.
      expect(
        find.bySemanticsLabel('12.º lugar, Ayrton (tu), 520 XP'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^1\.º lugar, .*a subir$')),
        findsOne,
      );
    });

    testWidgets('Turma e Escola mudam a lista', (tester) async {
      await abrir(tester, Rotas.liga);
      await tocar(tester, find.text('Turma'));
      expect(find.text('Liga Ouro'), findsNothing);
      expect(find.text('Sobem para Diamante'), findsNothing);
      expect(find.text('Rui'), findsOneWidget);

      await tocar(tester, find.text('Escola'));
      expect(find.text('10.ª B (a tua turma)'), findsOneWidget);
    });

    testWidgets('a carregar, o círculo verde', (tester) async {
      await abrir(tester, Rotas.liga, [
        ligaProvider.overrideWith((_) => Completer<Liga>().future),
      ]);
      expect(find.bySemanticsLabel('A carregar'), findsOneWidget);
    });

    testWidgets('sem rede, «Tentar outra vez» carrega de novo', (tester) async {
      var falhar = true;
      await abrir(tester, Rotas.liga, [
        ligaProvider.overrideWith((ref) async {
          if (falhar) throw Exception('Sem rede');
          return ref.watch(repositorioLigaProvider).ler();
        }),
      ]);
      expect(find.text('Tentar outra vez'), findsOneWidget);
      falhar = false;
      await tocar(tester, find.text('Tentar outra vez'));
      expect(find.text('Liga Ouro'), findsOneWidget);
    });
  });

  group('Medalhas', () {
    testWidgets('conta as ganhas e diz como se ganham as que faltam', (
      tester,
    ) async {
      await abrir(tester, Rotas.medalhas);
      expect(find.bySemanticsLabel('4 de 9 medalhas'), findsWidgets);
      expect(find.text('Ganhas'), findsOneWidget);
      expect(find.text('Por ganhar'), findsOneWidget);
      expect(find.bySemanticsLabel('Campeão, ganha'), findsOneWidget);
      // O que falta não se vê só pela cor: o cadeado e o texto.
      expect(
        find.bySemanticsLabel('30 dias, por ganhar: Joga 30 dias seguidos'),
        findsOneWidget,
      );
    });
  });

  group('Privacidade e dados', () {
    ProviderContainer contentor(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

    testWidgets('quem desafia e os interruptores mudam as escolhas', (
      tester,
    ) async {
      await abrir(tester, Rotas.privacidade);
      await tocar(tester, find.text('Ninguém'));
      expect(
        contentor(tester).read(definicoesProvider).quemDesafia,
        QuemDesafia.ninguem,
      );

      expect(contentor(tester).read(definicoesProvider).mostrarClasse, isFalse);
      await tocar(tester, find.bySemanticsLabel(RegExp('^Mostrar a classe')));
      expect(contentor(tester).read(definicoesProvider).mostrarClasse, isTrue);
    });

    testWidgets('diz o que guarda e leva a apagar a conta', (tester) async {
      await abrir(tester, Rotas.privacidade);
      expect(find.text('Os teus dados'), findsOneWidget);
      await tocar(tester, find.text('Apagar conta'));
      expect(find.byType(EcraApagarConta), findsOneWidget);
    });

    testWidgets('as Definições mostram o email escondido', (tester) async {
      await abrir(tester, Rotas.definicoes);
      expect(find.text('ay•••@gmail.com'), findsOneWidget);
    });
  });
}
