import 'dart:async';

import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/features/challenges/controlador_partida.dart';
import 'package:dondza/features/challenges/data/repositorio_desafios.dart';
import 'package:dondza/features/challenges/domain/partida.dart';
import 'package:dondza/features/challenges/f27_sem_ligacao_screen.dart';
import 'package:dondza/features/challenges/h39_avisos_screen.dart';
import 'package:dondza/features/challenges/k01_batalhas_screen.dart';
import 'package:dondza/features/challenges/k03_vs_screen.dart';
import 'package:dondza/features/challenges/k04_batalha_pergunta_screen.dart';
import 'package:dondza/features/challenges/k05_batalha_resultado_screen.dart';
import 'package:dondza/features/challenges/k07_amigos_screen.dart';
import 'package:dondza/features/challenges/k08_ronda_screen.dart';
import 'package:dondza/features/lesson/b12_errado_screen.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/convidado.dart';
import '../support/desafios_teste.dart';

/// Os caminhos dos Desafios: a batalha inteira, sem rede, amigos e avisos.
void main() {
  Future<void> open(
    WidgetTester tester,
    String route, {
    List<Override> extra = const [],
  }) async {
    await pumpDondza(
      tester,
      route,
      overrides: [
        ...guest(profile: RepositorioContaFalso.sample),
        ...extra,
      ],
    );
    await wait(tester);
  }

  testWidgets('batalha rápida: procura, joga 7 rondas e vê o resultado', (
    tester,
  ) async {
    final search = Completer<String>();
    await open(
      tester,
      Rotas.desafios,
      extra: [
        repositorioDesafiosProvider.overrideWithValue(
          RepositorioDesafiosTeste(dadosDesafios(), search: search),
        ),
      ],
    );
    await tester.tap(find.text('Jogar agora'));
    await wait(tester);
    expect(find.text('À procura de adversário'), findsOneWidget);

    search.complete('beto');
    await wait(tester);
    expect(
      find.descendant(of: find.byType(EcraVersus), matching: find.text('Beto')),
      findsOneWidget,
    );

    await tester.tap(find.text('Começar'));
    await wait(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DondzaApp)),
    );
    for (var round = 1; round <= 7; round++) {
      expect(find.byType(EcraBatalhaPergunta), findsOneWidget);
      final q = container.read(partidaProvider)!.question;
      await tester.tap(find.text(q.options[q.correct]));
      await wait(tester);
      expect(find.byType(EcraRonda), findsOneWidget);
      await tester.tap(
        find.text(round == 7 ? 'Ver resultado final' : 'Próxima ronda'),
      );
      await wait(tester);
    }
    expect(find.byType(EcraBatalhaResultado), findsOneWidget);
    expect(find.text('Ganhaste 7–3!'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Fechar'));
    await wait(tester);
    expect(find.byType(EcraBatalhas), findsOneWidget);
    expect(container.read(partidaProvider), isNull);
  });

  testWidgets('o tempo acaba: a ronda conta como errada', (tester) async {
    await open(tester, Rotas.batalhas, extra: desafios());
    await tester.tap(find.bySemanticsLabel('Jogar contra o Beto'));
    await wait(tester);
    expect(find.text('MATEMÁTICA RONDA 4 DE 7'), findsOneWidget);
    await tester.pump(const Duration(seconds: 16));
    await wait(tester);
    expect(find.byType(EcraRonda), findsOneWidget);
    expect(find.text('Sem resposta'), findsOneWidget);
  });

  testWidgets('sem rede, «Jogar agora» abre o F27', (tester) async {
    await open(
      tester,
      Rotas.desafios,
      extra: [...desafios(), ligadoProvider.overrideWithValue(false)],
    );
    await tester.tap(find.text('Jogar agora'));
    await wait(tester);
    expect(find.byType(EcraSemLigacao), findsOneWidget);
    expect(find.text('Sem ligação. Não faz mal.'), findsOneWidget);
  });

  testWidgets('K07: procurar filtra e «Desafiar» abre o K03', (tester) async {
    await open(tester, Rotas.batalhas, extra: desafios());
    await tester.tap(find.bySemanticsLabel('Desafiar um amigo'));
    await wait(tester);
    expect(find.byType(EcraAmigos), findsOneWidget);

    await tester.enterText(find.byType(EditableText), 'cát');
    await tester.pump();
    expect(find.text('Cátia'), findsOneWidget);
    expect(find.text('Beto'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Desafiar a Cátia'));
    await wait(tester);
    expect(
      find.descendant(
        of: find.byType(EcraVersus),
        matching: find.text('Cátia'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('K05 «Rever»: cada erro no B12 e no fim volta ao K01', (
    tester,
  ) async {
    final data = dadosDesafios();
    final match = jogar(
      Partida.start(data, opponent: data.person('beto'), category: 'cultura'),
      [true, true, false, true, false, true, true],
    );
    await open(
      tester,
      Rotas.batalhaResultado,
      extra: desafios(data: data, match: match),
    );
    await tester.tap(find.text('Rever as 2 que erraste'));
    await wait(tester);
    for (final round in [2, 4]) {
      expect(find.byType(EcraErrado), findsOneWidget);
      expect(find.text(match.questions[round].text), findsOneWidget);
      final q = match.questions[round];
      expect(
        find.text('Quase. A certa é ${q.options[q.correct]}.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Continuar'));
      await wait(tester);
    }
    expect(find.byType(EcraBatalhas), findsOneWidget);
  });

  testWidgets('X03 «Pedir a um amigo» abre o K07', (tester) async {
    await open(tester, Rotas.semVidas, extra: desafios());
    await tester.tap(find.text('Pedir a um amigo'));
    await wait(tester);
    expect(find.byType(EcraAmigos), findsOneWidget);
  });

  testWidgets('o sino abre o H39 e uma batalha leva à lista', (tester) async {
    await open(tester, Rotas.desafios, extra: desafios());
    await tester.tap(find.bySemanticsLabel('Notificações, 2 novas'));
    await wait(tester);
    expect(find.byType(EcraAvisos), findsOneWidget);
    await tester.tap(find.text('É a tua vez contra o Beto'));
    await wait(tester);
    expect(find.byType(EcraBatalhas), findsOneWidget);
  });
}

/// Deixa passar as transições (o relógio do K04 continua a contar, por
/// isso não se usa `pumpAndSettle`).
Future<void> wait(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
