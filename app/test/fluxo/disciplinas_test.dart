import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/design.dart' show Imagem;
import 'package:dondza/features/aprender/percebe_screen.dart';
import 'package:dondza/features/caminho/caminho_screen.dart';
import 'package:dondza/features/caminho/licao_screen.dart';
import 'package:dondza/features/disciplinas/disciplina_screen.dart';
import 'package:dondza/features/disciplinas/disciplinas_screen.dart';
import 'package:dondza/features/disciplinas/domain/caderno.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/disciplinas/geografia_screen.dart';
import 'package:dondza/features/disciplinas/widgets/fim_ronda.dart';
import 'package:dondza/features/disciplinas/widgets/painel_resposta.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/passos_ficheiro.dart';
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

  testWidgets('Início → Ver todas → História → caminho → Percebe → Marra', (
    tester,
  ) async {
    await abrir(tester, Rotas.inicio);
    await tester.tap(find.bySemanticsLabel(RegExp('Ver todas')));
    await settleImages(tester);
    expect(find.byType(EcraDisciplinas), findsOneWidget);
    expect(find.text('Jogos e tradições'), findsOneWidget);

    await tocar(tester, 'História de Moçambique');
    expect(find.byType(EcraCaminho), findsOneWidget);
    await tocar(tester, 'Começar o passo 1');
    expect(find.byType(EcraPercebe), findsOneWidget);
    // O quadro do passo 1, do ficheiro.
    final passo = passosDe('historia_mocambique')
        .doNivel(NivelTrilha.iniciante)
        .first;
    expect(find.text(passo.assunto), findsOneWidget);

    await tocar(tester, 'Percebi, quero experimentar');
    await tocar(tester, 'Continuar a marrar');
    expect(find.byType(EcraLicao), findsOneWidget);
    expect(find.text('1 de 10'), findsOneWidget);
  });

  testWidgets('uma disciplina do Início abre o caminho dela', (tester) async {
    await abrir(tester, Rotas.inicio);
    await tocar(tester, 'Física');
    expect(find.byType(EcraCaminho), findsOneWidget);
    expect(find.text('Começar o passo 1'), findsOneWidget);
  });

  testWidgets('Disciplinas: as começadas primeiro, por uso', (tester) async {
    final cadernos = [
      for (final (i, id) in ['mat', 'por', 'fis', 'bio'].indexed)
        Caderno(
          disciplina: Disciplina(
            id: id,
            nome: id,
            imagem: '',
            temas: '',
            porNivel: const {},
          ),
          usos: [0, 3, 9, 0][i],
        ),
    ];
    expect(
      [for (final c in EcraDisciplinas.ordenar(cadernos)) c.id],
      [
        'fis', 'por', 'mat', 'bio', //
      ],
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

  testWidgets('errar mostra o Dondo, a certa e a explicação', (tester) async {
    await abrir(tester, Rotas.jogoDisciplina('his'));
    const explicacao =
        'A FRELIMO foi fundada em 1962, em Dar es Salaam, na Tanzânia.';
    expect(find.text(explicacao), findsNothing);

    await tocar(tester, '1970');
    await tocar(tester, 'Verificar');
    expect(find.text('A certa é: 1962'), findsOneWidget);
    expect(find.text(explicacao), findsOneWidget);
    expect(_dondo('masc_ups.png'), findsOneWidget);

    await tocar(tester, 'Continuar');
    expect(find.text(explicacao), findsNothing);
    await tocar(tester, '1962');
    await tocar(tester, 'Verificar');
    // Ao acertar: o Dondo feliz, sem explicação.
    expect(find.text('Certo!'), findsOneWidget);
    expect(_dondo('masc_boa.png'), findsOneWidget);
    expect(find.text(explicacao), findsNothing);
  });

  testWidgets('letra a 200 %: a explicação cabe sem tapar o botão', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(tester, Rotas.jogoDisciplina('his'));
    await tocar(tester, '1970');
    await tocar(tester, 'Verificar');
    expect(find.text('A certa é: 1962'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('20 s sem responder: o Dondo fica a pensar', (tester) async {
    await abrir(tester, Rotas.jogoDisciplina('his'));
    // A abertura já levou uns segundos: o tempo conta de uma escolha.
    await tocar(tester, '1970');
    expect(find.text('Pensa com calma.'), findsNothing);

    await tester.pump(PainelResposta.esperaPensar);
    await tester.pump();
    expect(find.text('Pensa com calma.'), findsOneWidget);
    expect(_dondo('masc_pensa.png'), findsOneWidget);

    // Tocar noutra opção volta a contar o tempo.
    await tester.tap(find.text('1964'));
    await tester.pump();
    expect(find.text('Pensa com calma.'), findsNothing);

    await tocar(tester, 'Verificar');
    expect(find.text('Pensa com calma.'), findsNothing);
    expect(find.text('A certa é: 1962'), findsOneWidget);
  });

  testWidgets('a disciplina abre o Caminho com os 3 níveis', (tester) async {
    await abrir(tester, Rotas.disciplina('his'));
    await tocar(tester, 'Ver o caminho');
    expect(find.byType(EcraCaminho), findsOneWidget);
    for (final nivel in ['Iniciante', 'Médio', 'Difícil']) {
      expect(find.textContaining(nivel), findsWidgets, reason: nivel);
    }

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await settleImages(tester);
    expect(find.byType(EcraDisciplina), findsOneWidget);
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

/// O Dondo numa pose (`masc_boa.png`).
Finder _dondo(String ficheiro) =>
    find.byWidgetPredicate((w) => w is Imagem && w.ficheiro == ficheiro);
