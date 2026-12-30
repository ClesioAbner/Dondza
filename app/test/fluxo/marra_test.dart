import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/caminho/data/repositorio_marra.dart';
import 'package:dondza/features/denuncias/data/repositorio_denuncias.dart';
import 'package:dondza/features/denuncias/domain/denuncia.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// A Marra de um passo (`13-quiz-e-passos`): confirmar, o painel, parar a
/// meio e voltar, «Há um erro» e os resultados com 0, 6, 7, 9 e 10 certas.
void main() {
  late RepositorioCaminhoMemoria caminhos;
  late RepositorioMarraMemoria marras;
  late RepositorioDenunciasFalso denuncias;
  late RepositorioQuizPng quiz;

  setUp(() {
    caminhos = RepositorioCaminhoMemoria();
    marras = RepositorioMarraMemoria();
    denuncias = RepositorioDenunciasFalso();
    quiz = RepositorioQuizPng();
  });

  Future<void> abrir(WidgetTester tester, String rota) async {
    await pumpDondza(
      tester,
      rota,
      overrides: <Override>[
        ...sessao(),
        repositorioQuizProvider.overrideWithValue(quiz),
        repositorioCaminhoProvider.overrideWithValue(caminhos),
        repositorioMarraProvider.overrideWithValue(marras),
        repositorioDenunciasProvider.overrideWithValue(denuncias),
        // O lembrete já foi perguntado: os botões vão logo para o destino.
        servicoLembretesProvider.overrideWithValue(ServicoLembretesFalso()),
        repositorioLembretesProvider.overrideWithValue(
          RepositorioLembretesMemoria(perguntado: true),
        ),
      ],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto).last);
    await esperar(tester);
  }

  /// Responde a uma pergunta: «144» é a certa, «24» a errada.
  Future<void> responder(WidgetTester tester, {required bool certa}) async {
    await tocar(tester, certa ? '144' : '24');
    await tocar(tester, 'Confirmar');
    await tocar(tester, certa ? 'Próxima' : 'Percebi, próxima');
  }

  /// As 10 perguntas, com as [certas] primeiras certas.
  Future<void> fazerMarra(WidgetTester tester, int certas) async {
    for (var i = 0; i < 10; i++) {
      await responder(tester, certa: i < certas);
    }
    await settleImages(tester);
  }

  final marra = Rotas.licao('mat', NivelTrilha.iniciante, 0);

  testWidgets('«Confirmar» só acende depois de escolher', (tester) async {
    await abrir(tester, marra);
    expect(find.text('1 de 10'), findsOneWidget);
    expect(find.text('Matemática, passo 1'), findsOneWidget);
    await tocar(tester, 'Confirmar');
    // Sem escolha, nada muda.
    expect(find.text('Certa.'), findsNothing);
    await tocar(tester, '144');
    await tocar(tester, 'Confirmar');
    expect(find.text('Certa.'), findsOneWidget);
    expect(find.text('12 × 12 = 144.'), findsOneWidget);
    expect(find.text('Próxima'), findsOneWidget);
    await tocar(tester, 'Próxima');
    expect(find.text('2 de 10'), findsOneWidget);
    expect(find.bySemanticsLabel('Pergunta 2 de 10, 1 certa'), findsOneWidget);
  });

  testWidgets('errada: «Era 144.» e «Esta volta a aparecer.»', (tester) async {
    await abrir(tester, marra);
    await tocar(tester, '24');
    await tocar(tester, 'Confirmar');
    expect(find.text('Era 144.'), findsOneWidget);
    expect(find.text('12 × 12 = 144. Esta volta a aparecer.'), findsOneWidget);
    expect(find.text('Percebi, próxima'), findsOneWidget);
  });

  for (final (certas, titulo, corpo) in [
    (0, 'Ainda não.', '0 certas em 10.\nFaltaram-te 7.'),
    (6, 'Ainda não.', '6 certas em 10.\nFaltou-te 1.'),
    (7, 'Passaste!', '7 certas em 10'),
    (9, 'Passaste!', '9 certas em 10'),
    (10, 'Todas certas!', '10 em 10.\nManingue nice!'),
  ]) {
    testWidgets('$certas certas: «$titulo»', (tester) async {
      await abrir(tester, marra);
      await fazerMarra(tester, certas);
      expect(find.text(titulo), findsOneWidget);
      expect(find.text(corpo), findsOneWidget);
      expect(find.text('passas com 7'), findsOneWidget);
      final passou = certas >= 7;
      expect(caminhos.ler()['mat']!.passo, passou ? 1 : 0);
      expect(
        find.text(passou ? 'O passo 2 já está aberto' : 'Ficas no passo 1'),
        findsOneWidget,
      );
      // Acabou: já não está a meio.
      expect(marras.ler(), isEmpty);
    });
  }

  testWidgets('ainda não: «Tentar outra vez» e «Ver o quadro primeiro»', (
    tester,
  ) async {
    await abrir(tester, marra);
    await fazerMarra(tester, 3);
    await tocar(tester, 'Tentar outra vez');
    await settleImages(tester);
    expect(find.text('1 de 10'), findsOneWidget);
    // A tentativa ficou guardada para repetir.
    expect(
      caminhos.ler()['mat']!.tentativa(NivelTrilha.iniciante, 1),
      isNotNull,
    );

    await fazerMarra(tester, 3);
    await tocar(tester, 'Ver o quadro primeiro');
    await settleImages(tester);
    expect(find.text('Percebi, quero experimentar'), findsOneWidget);
  });

  testWidgets('falhar três vezes seguidas não fecha nada', (tester) async {
    await abrir(tester, marra);
    for (var vez = 0; vez < 3; vez++) {
      await fazerMarra(tester, 2);
      expect(find.text('Ainda não.'), findsOneWidget);
      await tocar(tester, 'Tentar outra vez');
      await settleImages(tester);
    }
    expect(find.text('1 de 10'), findsOneWidget);
    expect(caminhos.ler()['mat']!.passo, 0);
  });

  testWidgets('«Rever as 3 que falhei» mostra-as e volta ao resultado', (
    tester,
  ) async {
    await abrir(tester, marra);
    await fazerMarra(tester, 7);
    await tocar(tester, 'Rever as 3 que falhei');
    await settleImages(tester);
    expect(find.text('1 de 3'), findsOneWidget);
    expect(find.text('Era 144.'), findsOneWidget);
    await tocar(tester, 'Próxima');
    await tocar(tester, 'Próxima');
    expect(find.text('3 de 3'), findsOneWidget);
    await tocar(tester, 'Voltar ao resultado');
    await settleImages(tester);
    expect(find.text('Passaste!'), findsOneWidget);
    // Rever não muda a nota.
    expect(caminhos.ler()['mat']!.melhor(NivelTrilha.iniciante, 1), 7);
  });

  testWidgets('repetir um passo já passado não anda no mapa', (tester) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': progressoAte(NivelTrilha.iniciante, 3),
    });
    await abrir(tester, marra);
    await fazerMarra(tester, 2);
    expect(find.text('Ainda não.'), findsOneWidget);
    expect(caminhos.ler()['mat']!.passo, 3);
    expect(caminhos.ler()['mat']!.passou(NivelTrilha.iniciante, 1), isTrue);
  });

  testWidgets('o 5.º do Difícil: «Acabaste tudo!»', (tester) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': progressoAte(NivelTrilha.dificil, 4),
    });
    await abrir(tester, Rotas.licao('mat', NivelTrilha.dificil, 4));
    await fazerMarra(tester, 8);
    expect(find.text('Acabaste tudo!'), findsOneWidget);
    expect(find.text('15 passos, do Iniciante ao Difícil.'), findsOneWidget);
    expect(find.bySemanticsLabel('Difícil, 5 de 5'), findsOneWidget);
    await tocar(tester, 'Repetir Matemática');
    await settleImages(tester);
    expect(find.text('Escolher outra disciplina'), findsWidgets);
  });

  testWidgets('parar na pergunta 3, fechar a app e voltar à mesma', (
    tester,
  ) async {
    await abrir(tester, marra);
    await responder(tester, certa: true);
    await responder(tester, certa: false);
    expect(find.text('3 de 10'), findsOneWidget);

    // O botão voltar do Android pergunta antes de parar.
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(find.text('Queres parar aqui?'), findsOneWidget);
    expect(
      find.text(
        'Guardamos o que já fizeste. Quando voltares, continuas na '
        'pergunta 3.',
      ),
      findsOneWidget,
    );
    await tocar(tester, 'Continuar a marrar');
    expect(find.text('3 de 10'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Parar'));
    await esperar(tester);
    await tocar(tester, 'Parar por agora');
    await settleImages(tester);
    expect(find.text('Começar o passo 1'), findsOneWidget);
    expect(marras.ler()['mat']!.continua, 3);

    // A app fecha e abre outra vez: o passo actual continua a Marra.
    await tester.pumpWidget(const SizedBox());
    await abrir(tester, Rotas.caminho('mat'));
    await tocar(tester, 'Começar o passo 1');
    await settleImages(tester);
    expect(find.text('3 de 10'), findsOneWidget);
    expect(find.bySemanticsLabel('Pergunta 3 de 10, 1 certa'), findsOneWidget);
    // As respostas antigas contam: 1 + 7 certas passam.
    for (var i = 0; i < 8; i++) {
      await responder(tester, certa: i < 7);
    }
    await settleImages(tester);
    expect(find.text('Passaste!'), findsOneWidget);
    expect(find.text('8 certas em 10'), findsOneWidget);
  });

  testWidgets('«É ofensiva» envia e esconde a pergunta', (tester) async {
    await abrir(tester, marra);
    await tocar(tester, '24');
    await tocar(tester, 'Confirmar');
    await tester.tap(find.bySemanticsLabel('Há um erro nesta pergunta'));
    await esperar(tester);
    expect(find.text('O que se passa com esta pergunta?'), findsOneWidget);
    // Na app não há «Não é do meu documento».
    expect(find.text('Não é do meu documento'), findsNothing);
    await tocar(tester, 'É ofensiva');
    await tocar(tester, 'Enviar');
    expect(find.text('Obrigado. Vamos ver.'), findsOneWidget);
    expect(denuncias.enviadas.single.motivo, MotivoDenuncia.ofensiva);
    expect(denuncias.enviadas.single.origem, OrigemDenuncia.app);
    expect(denuncias.enviadas.single.idPergunta, 'marra-png-1');
    expect(quiz.escondidas, ['marra-png-1']);
    // Continua onde estava.
    expect(find.text('Percebi, próxima'), findsOneWidget);
  });

  testWidgets('«Cancelar» na folha não envia nada', (tester) async {
    await abrir(tester, marra);
    await tocar(tester, '144');
    await tocar(tester, 'Confirmar');
    await tester.tap(find.bySemanticsLabel('Há um erro nesta pergunta'));
    await esperar(tester);
    await tocar(tester, 'Cancelar');
    expect(denuncias.enviadas, isEmpty);
    expect(find.text('Próxima'), findsOneWidget);
  });
}
