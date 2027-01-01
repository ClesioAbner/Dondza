import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/liga/liga_screen.dart';
import 'package:dondza/features/turmas/data/repositorio_turmas.dart';
import 'package:dondza/features/turmas/domain/turma.dart';
import 'package:dondza/features/turmas/entrar_turma_screen.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Entrar numa turma (`4-entrar-com-codigo`, `4-entrar-confirmar`): ao 8.º
/// algarismo, «É esta?»; só entra com «Entrar na turma».
void main() {
  setUpAll(loadAppFonts);

  Future<RepositorioTurmasFalso> abrir(
    WidgetTester tester, {
    String rota = Rotas.entrarTurmaCaminho,
    RepositorioTurmasFalso? turmas,
  }) async {
    final repositorio = turmas ?? RepositorioTurmasFalso();
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(),
        repositorioTurmasProvider.overrideWithValue(repositorio),
      ],
    );
    await esperar(tester);
    return repositorio;
  }

  Future<void> escrever(WidgetTester tester, String codigo) async {
    await tester.enterText(find.byType(EditableText), codigo);
    await esperar(tester);
  }

  group('o código', () {
    test('só os algarismos, com os zeros à esquerda', () {
      expect(Turma.limpar('4829 1570'), '48291570');
      expect(Turma.limpar('0048-2915'), '00482915');
      expect(Turma.eCodigo('4829 1570'), isTrue);
      expect(Turma.eCodigo('4829 157'), isFalse);
      expect(Turma.eCodigo('Entra: 48291570'), isFalse);
    });

    test('«1 colega» e «28 colegas»', () {
      final turma = RepositorioTurmasFalso.exemplo['48291570']!;
      expect(turma.resumo, '28 colegas, criada por Ayrton');
      expect(
        RepositorioTurmasFalso.exemplo['00482915']!.resumo,
        '1 colega, criada por Nelson',
      );
    });
  });

  testWidgets('ver a turma e não entrar', (tester) async {
    final turmas = await abrir(tester);
    await escrever(tester, '4829157');
    expect(find.text('É esta?'), findsNothing);

    await escrever(tester, '48291570');
    expect(find.text('É esta?'), findsOneWidget);
    expect(find.text('12.ª B'), findsOneWidget);
    expect(find.text('28 colegas, criada por Ayrton'), findsOneWidget);
    // Procurar não junta ninguém.
    expect(turmas.entradas, isEmpty);

    // Apagar um algarismo esconde a turma.
    await escrever(tester, '4829157');
    expect(find.text('É esta?'), findsNothing);
    expect(turmas.entradas, isEmpty);
  });

  testWidgets('«Entrar na turma» entra e abre a Turma da Liga', (tester) async {
    final turmas = await abrir(tester);
    await escrever(tester, '48291570');
    await tester.tap(find.text('Entrar na turma'));
    await esperar(tester);
    expect(turmas.entradas, ['48291570']);
    expect(find.byType(EcraLiga), findsOneWidget);
    expect(find.text('Entrar noutra turma'), findsOneWidget);
  });

  testWidgets('um código com zeros à esquerda', (tester) async {
    await abrir(tester);
    await escrever(tester, '00482915');
    expect(find.text('10.ª A'), findsOneWidget);
    expect(find.text('1 colega, criada por Nelson'), findsOneWidget);
  });

  testWidgets('colar «4829 1570»', (tester) async {
    await abrir(tester);
    await escrever(tester, '4829 1570');
    expect(find.text('12.ª B'), findsOneWidget);
  });

  testWidgets('o link do convite abre com o código e procura', (tester) async {
    final turmas = await abrir(tester, rota: '/turma/48291570');
    expect(find.byType(EcraEntrarTurma), findsOneWidget);
    expect(find.text('12.ª B'), findsOneWidget);
    expect(turmas.entradas, isEmpty);
  });

  testWidgets('uma turma cheia', (tester) async {
    await abrir(tester);
    await escrever(tester, '11112222');
    expect(find.text(EcraEntrarTurma.cheia), findsOneWidget);
    expect(find.text('É esta?'), findsNothing);
  });

  testWidgets('um código antigo', (tester) async {
    await abrir(tester);
    await escrever(tester, '99999999');
    expect(find.text(EcraEntrarTurma.semTurma), findsOneWidget);
  });

  testWidgets('códigos errados a mais: espera um pouco', (tester) async {
    await abrir(tester, turmas: RepositorioTurmasFalso(tentativas: 2));
    for (final codigo in ['11111111', '22222222', '48291570']) {
      await escrever(tester, codigo);
    }
    expect(find.text(EcraEntrarTurma.muitasVezes), findsOneWidget);
  });

  testWidgets('quem já lá está vai directo para a turma', (tester) async {
    final turmas = await abrir(tester);
    await escrever(tester, '10101010');
    expect(find.byType(EcraLiga), findsOneWidget);
    expect(turmas.entradas, isEmpty);
  });
}
