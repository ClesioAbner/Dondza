import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/disciplinas/disciplina_screen.dart';
import 'package:dondza/features/disciplinas/disciplinas_screen.dart';
import 'package:dondza/features/disciplinas/geografia_screen.dart';
import 'package:dondza/features/disciplinas/quiz_screen.dart';
import 'package:dondza/features/disciplinas/widgets/fim_ronda.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// Disciplinas (fluxo 3): Início → Outras → D_xxx → Q_xxx → fim e revisão;
/// D_geo e os seus jogos.
void main() {
  setUpAll(loadAppFonts);

  Future<void> abrir(WidgetTester tester, String rota) async {
    await pumpDondza(tester, rota, overrides: [...sessao(), ...quizPng()]);
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    // Os dados vêm de ficheiros: precisam de tempo real para carregar.
    await settleImages(tester);
  }

  testWidgets('Início → Ver todas → História → Jogar', (tester) async {
    await abrir(tester, Rotas.inicio);
    await tester.tap(find.bySemanticsLabel(RegExp('Ver todas')));
    await settleImages(tester);
    expect(find.byType(EcraDisciplinas), findsOneWidget);
    expect(find.text('Jogos e tradições'), findsOneWidget);

    await tocar(tester, 'História de Moçambique');
    expect(find.byType(EcraDisciplina), findsOneWidget);
    expect(find.text('16 perguntas · Iniciante a Difícil'), findsOneWidget);

    await tocar(tester, 'Jogar 10 perguntas');
    expect(find.byType(EcraQuiz), findsOneWidget);
    expect(find.text('Em que ano foi fundada a FRELIMO?'), findsOneWidget);
  });

  testWidgets('a disciplina em destaque abre o seu menu', (tester) async {
    await abrir(tester, Rotas.inicio);
    await tocar(tester, 'Física');
    expect(find.byType(EcraDisciplina), findsOneWidget);
    expect(
      find.text('Grandezas e unidades · Forças e movimento · Electricidade'),
      findsOneWidget,
    );
  });

  testWidgets('uma ronda inteira: verificar, continuar, fim e revisão', (
    tester,
  ) async {
    await abrir(tester, Rotas.jogoDisciplina('his'));

    // Sem escolha, «Verificar» não faz nada.
    await tocar(tester, 'Verificar');
    expect(find.text('Certo!'), findsNothing);

    await tocar(tester, '1970');
    await tocar(tester, 'Verificar');
    expect(find.text('A certa é: 1962'), findsOneWidget);
    expect(find.bySemanticsLabel('1962, resposta certa'), findsOneWidget);
    expect(find.bySemanticsLabel('1970, resposta errada'), findsOneWidget);
    await tocar(tester, 'Continuar');
    expect(find.text('2/10'), findsOneWidget);

    for (var i = 2; i <= 10; i++) {
      await tocar(tester, '1962');
      await tocar(tester, 'Verificar');
      expect(find.text('Certo!'), findsOneWidget);
      await tocar(tester, 'Continuar');
    }
    expect(find.byType(FimRonda), findsOneWidget);
    expect(find.text('Acertaste 9 de 10.'), findsOneWidget);
    expect(find.text('A tua resposta: 1970'), findsOneWidget);
    expect(find.text('Certa: 1962'), findsOneWidget);

    await tocar(tester, 'Jogar outra vez');
    expect(find.byType(FimRonda), findsNothing);
    expect(find.text('1/10'), findsOneWidget);
  });

  testWidgets('o × sai do jogo para a disciplina', (tester) async {
    await abrir(tester, Rotas.disciplina('his'));
    await tocar(tester, 'Jogar 10 perguntas');
    await tester.tap(find.bySemanticsLabel('Sair'));
    await settleImages(tester);
    expect(find.byType(EcraDisciplina), findsOneWidget);
  });

  testWidgets('Geografia: o menu e os seus jogos', (tester) async {
    await abrir(tester, Rotas.disciplina('geo'));
    expect(find.byType(EcraGeografia), findsOneWidget);
    expect(find.text('46 países'), findsOneWidget);
    expect(find.text('14 perguntas'), findsOneWidget);

    await tocar(tester, 'Que bandeira é?');
    expect(find.text('De que país é esta bandeira?'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Sair'));
    await settleImages(tester);

    await tocar(tester, 'Toca na certa');
    await tester.tap(find.bySemanticsLabel('Argentina'));
    await esperar(tester);
    await tocar(tester, 'Verificar');
    expect(find.text('Certo!'), findsOneWidget);
    expect(find.bySemanticsLabel('Argentina, resposta certa'), findsOneWidget);
  });

  testWidgets('uma disciplina que não existe', (tester) async {
    await abrir(tester, Rotas.disciplina('xyz'));
    expect(find.text('Esta disciplina não existe.'), findsOneWidget);
  });
}
