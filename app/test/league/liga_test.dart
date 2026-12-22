import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/numeros.dart';
import 'package:dondza/features/league/c15_turma_screen.dart';
import 'package:dondza/features/league/domain/classificacao.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/convidado.dart';

void main() {
  setUpAll(loadAppFonts);

  group('Numeros.milhares', () {
    test('separa os milhares com um espaço que não parte', () {
      expect(Numeros.milhares(870), '870');
      expect(Numeros.milhares(1420), '1\u00A0420');
      expect(Numeros.milhares(1234567), '1\u00A0234\u00A0567');
      expect(Numeros.milhares(-1500), '-1\u00A0500');
    });
  });

  group('Liga', () {
    Liga league({int days = 3, List<int> points = const [10, 30, 20]}) {
      return Liga.fromJson({
        'league': 'Liga Ouro',
        'nextLeague': 'Diamante',
        'endsInDays': days,
        'promoted': 5,
        'className': '10ª B',
        'rankings': {
          for (final scope in Ambito.values)
            scope.name: [
              for (final (i, p) in points.indexed) {'name': 'P$i', 'points': p},
            ],
        },
      });
    }

    test('a frase do cartão diz quando termina e quantos sobem', () {
      expect(
        league().summary,
        'Termina em 3 dias. Os 5 primeiros sobem para Diamante.',
      );
      expect(league(days: 1).summary, startsWith('Termina amanhã.'));
      expect(league(days: 0).summary, startsWith('Termina hoje.'));
    });

    test('a classificação fica ordenada por pontos', () {
      final places = league().rankings[Ambito.liga]!;
      expect([for (final p in places) p.points], [30, 20, 10]);
    });
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder.last);
    await settleImages(tester);
  }

  testWidgets('R01: a linha da pessoa usa o nome do perfil', (tester) async {
    await pumpDondza(
      tester,
      Rotas.liga,
      overrides: guest(
        profile: RepositorioContaFalso.sample.copyWith(name: 'Rosa Tembe'),
      ),
    );
    await settleImages(tester);
    expect(find.text('Rosa (tu)'), findsOneWidget);
    expect(find.text('SOBEM PARA DIAMANTE'), findsOneWidget);
  });

  testWidgets('R01: o convidado aparece como «Convidado (tu)»', (tester) async {
    await pumpDondza(tester, Rotas.liga, overrides: guest());
    await settleImages(tester);
    expect(find.text('Convidado (tu)'), findsOneWidget);
  });

  testWidgets('R01: Turma e Escola mudam a lista', (tester) async {
    await pumpDondza(
      tester,
      Rotas.liga,
      overrides: guest(profile: RepositorioContaFalso.sample),
    );
    await settleImages(tester);

    await tap(tester, find.text('Turma'));
    expect(find.text('Liga Ouro'), findsNothing);
    expect(find.text('SOBEM PARA DIAMANTE'), findsNothing);
    expect(find.text('Hélder'), findsOneWidget);

    await tap(tester, find.text('Escola'));
    expect(find.text('10ª B (a tua turma)'), findsOneWidget);
  });

  testWidgets('R01 → C15 pelo botão da turma, e volta', (tester) async {
    await pumpDondza(
      tester,
      Rotas.liga,
      overrides: guest(profile: RepositorioContaFalso.sample),
    );
    await settleImages(tester);
    await tap(tester, find.bySemanticsLabel('Ranking da turma'));
    expect(find.byType(EcraTurma), findsOneWidget);
    expect(find.text('A turma está a subir'), findsOneWidget);

    await tap(tester, find.bySemanticsLabel('Voltar'));
    expect(find.byType(EcraTurma), findsNothing);
    expect(find.text('Liga Ouro'), findsOneWidget);
  });
}
