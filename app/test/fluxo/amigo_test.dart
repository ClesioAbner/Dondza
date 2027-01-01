import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/features/jogar/amigo_screen.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
import 'package:dondza/features/jogar/desafio_recebido_screen.dart';
import 'package:dondza/features/jogar/domain/amigo.dart';
import 'package:dondza/features/jogar/domain/bloqueada.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/jogar/domain/entre_nos.dart';
import 'package:dondza/features/jogar/duelo_screen.dart';
import 'package:dondza/features/jogar/falta_amigo_screen.dart';
import 'package:dondza/features/jogar/fim_duelo_screen.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/sessao.dart';

/// Com um amigo (`6-jogar/5-…`): «Desafia um amigo» com quem te ganhou
/// primeiro e só as frases do ficheiro; o desafio jogado por cada um
/// quando pode («Falta o amigo»); o desafio recebido; e as opções de uma
/// pessoa (tirar, bloquear, denunciar).
void main() {
  setUpAll(loadAppFonts);

  late RepositorioAmigosFalso amigos;
  late PartilhaFalsa partilha;

  setUp(() {
    amigos = RepositorioAmigosFalso(relogio: () => agoraTeste);
    partilha = PartilhaFalsa();
  });

  Future<void> abrir(
    WidgetTester tester, {
    String rota = Rotas.amigo,
    List<Override>? extra,
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(),
        ...comDuelos(duelosTeste()),
        partilhaProvider.overrideWithValue(partilha),
        ...extra ?? [repositorioAmigosProvider.overrideWithValue(amigos)],
      ],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await esperar(tester);
  }

  /// As 10 perguntas do desafio, todas certas (sem esperar pelo amigo).
  Future<void> jogarDez(WidgetTester tester) async {
    for (var i = 0; i < RegrasDuelo.perguntas; i++) {
      await tocar(tester, 'x = 4');
      await tester.pump(RegrasDuelo.mostrarCerta);
      await esperar(tester);
    }
  }

  group('Desafia um amigo', () {
    testWidgets('quem te ganhou a última vem primeiro, com as frases dele', (
      tester,
    ) async {
      await abrir(tester);
      final x = [
        for (final nome in ['Nelson', 'Adélia', 'Célia', 'Ivan', 'Convidar'])
          tester.getCenter(find.text(nome)).dx,
      ];
      expect(x, orderedEquals([...x]..sort()));
      expect(find.text('Nelson ganhou-te 5 a 4.'), findsOneWidget);
      expect(find.text('O que lhe dizes?'), findsOneWidget);
      for (final frase in [
        'Quero jogar outra vez!',
        'Agora ganho eu.',
        'Vamos marrar juntos?',
      ]) {
        expect(find.text(frase), findsOneWidget);
      }
      // A primeira já vem escolhida.
      expect(
        find.bySemanticsLabel('Quero jogar outra vez!').evaluate().length,
        greaterThan(0),
      );
    });

    testWidgets('escolher outro amigo muda o resumo e as frases', (
      tester,
    ) async {
      await abrir(tester);
      await tocar(tester, 'Adélia');
      expect(find.text('Da última vez, ganhaste 6 a 4.'), findsOneWidget);
      expect(find.text('Vamos jogar outra vez?'), findsOneWidget);
      await tocar(tester, 'Célia');
      expect(find.text('Da última vez, empataram 3 a 3.'), findsOneWidget);
      expect(find.text('Vamos desempatar!'), findsOneWidget);
      await tocar(tester, 'Ivan');
      expect(find.text('Ainda não jogaste com Ivan.'), findsOneWidget);
      expect(find.text('Queres jogar comigo?'), findsOneWidget);
    });

    testWidgets('«Desafiar» de outro ecrã já traz a pessoa escolhida', (
      tester,
    ) async {
      await abrir(tester, rota: Rotas.desafiar('ce'));
      expect(find.text('Da última vez, empataram 3 a 3.'), findsOneWidget);
    });

    testWidgets(
      '«Enviar desafio» manda a frase escolhida e joga já as 10; no fim, '
      '«Falta Nelson»',
      (tester) async {
        await pumpDondza(
          tester,
          Rotas.jogar,
          overrides: [
            ...sessao(),
            ...comDuelos(duelosTeste()),
            partilhaProvider.overrideWithValue(partilha),
            repositorioAmigosProvider.overrideWithValue(amigos),
          ],
        );
        await settleImages(tester);
        await tocar(tester, 'Com um amigo');
        await settleImages(tester);
        await tocar(tester, 'Agora ganho eu.');
        await tocar(tester, 'Enviar desafio');
        expect(amigos.enviados, [(amigo: 'ne', frase: 'Agora ganho eu.')]);
        expect(find.byType(EcraDuelo), findsOneWidget);
        expect(find.text('Desafio enviado a Nelson.'), findsOneWidget);
        // Nelson não está ligado: não há «À espera de Nelson...».
        await tocar(tester, 'x = 4');
        expect(find.textContaining('À espera'), findsNothing);
        await tester.pump(RegrasDuelo.mostrarCerta);
        await esperar(tester);
        for (var i = 1; i < RegrasDuelo.perguntas; i++) {
          await tocar(tester, 'x = 4');
          await tester.pump(RegrasDuelo.mostrarCerta);
          await esperar(tester);
        }

        expect(find.byType(EcraFaltaAmigo), findsOneWidget);
        expect(find.text('Desafio a Nelson'), findsOneWidget);
        expect(find.text('Já jogaste.\nFalta Nelson.'), findsOneWidget);
        expect(find.text('10 certas em 10'), findsOneWidget);
        expect(find.text('Ainda não jogou'), findsOneWidget);
        expect(
          find.text(
            'Avisamos-te quando Nelson acabar. Tem até amanhã às 10:00.',
          ),
          findsOneWidget,
        );
        await tocar(tester, 'Voltar ao Início');
        expect(find.byType(EcraFaltaAmigo), findsNothing);
      },
    );

    testWidgets('«Convidar» partilha o convite da app', (tester) async {
      await abrir(tester);
      await tocar(tester, 'Convidar');
      expect(partilha.partilhados.single.texto, Partilha.convite);
    });

    testWidgets('sem amigos: o Dondo e só «Convidar»', (tester) async {
      await abrir(
        tester,
        extra: [
          repositorioAmigosProvider.overrideWithValue(
            RepositorioAmigosFalso(amigos: const []),
          ),
        ],
      );
      expect(find.text('Ainda não tens amigos aqui'), findsOneWidget);
      expect(find.text('Enviar desafio'), findsNothing);
      await tocar(tester, 'Convidar');
      expect(partilha.partilhados, hasLength(1));
    });

    testWidgets('a carregar e erro, com «Tentar outra vez»', (tester) async {
      final falha = _AmigosQueFalham();
      await abrir(
        tester,
        extra: [repositorioAmigosProvider.overrideWithValue(falha)],
      );
      expect(find.text('Tentar outra vez'), findsOneWidget);
      await tocar(tester, 'Tentar outra vez');
      expect(falha.pedidos, 2);
    });

    testWidgets('nunca se escreve texto livre', (tester) async {
      await abrir(tester);
      expect(find.byType(EcraDesafiarAmigo), findsOneWidget);
      expect(find.byType(EditableText), findsNothing);
    });
  });

  group('Opções da pessoa', () {
    Future<void> opcoes(WidgetTester tester, String nome) async {
      await tester.longPress(find.text(nome));
      await esperar(tester);
    }

    testWidgets('carregar num amigo: as quatro opções', (tester) async {
      await abrir(tester);
      await opcoes(tester, 'Célia');
      for (final texto in [
        'Desafiar',
        'Tirar dos amigos',
        'Bloquear',
        'Denunciar nome ou fotografia',
      ]) {
        expect(find.text(texto), findsOneWidget);
      }
      await tocar(tester, 'Desafiar');
      expect(find.text('Da última vez, empataram 3 a 3.'), findsOneWidget);
    });

    testWidgets('«Tirar dos amigos» tira-o da fila', (tester) async {
      await abrir(tester);
      await opcoes(tester, 'Ivan');
      await tocar(tester, 'Tirar dos amigos');
      expect(find.text('Tiraste Ivan dos amigos.'), findsOneWidget);
      expect(find.text('Ivan'), findsNothing);
    });

    testWidgets('«Bloquear» e «Denunciar» vão para o servidor', (tester) async {
      await abrir(tester);
      await opcoes(tester, 'Adélia');
      await tocar(tester, 'Denunciar nome ou fotografia');
      expect(amigos.denunciados, ['ad']);
      expect(find.text('Obrigado. Vamos ver.'), findsOneWidget);

      await opcoes(tester, 'Adélia');
      await tocar(tester, 'Bloquear');
      expect(amigos.bloqueados, ['ad']);
      expect(find.text('Bloqueaste Adélia.'), findsOneWidget);
      expect(find.text('Adélia'), findsNothing);
    });
  });

  group('Desafio recebido', () {
    late RepositorioAmigosFalso comDesafio;

    setUp(() {
      comDesafio = RepositorioAmigosFalso(
        recebidos: [desafioNelson],
        relogio: () => agoraTeste,
      );
    });

    testWidgets('abre por cima de Jogar, uma vez; «Agora não» recusa', (
      tester,
    ) async {
      await abrir(
        tester,
        rota: Rotas.jogar,
        extra: [repositorioAmigosProvider.overrideWithValue(comDesafio)],
      );
      expect(find.byType(EcraDesafioRecebido), findsOneWidget);
      expect(find.text('Nelson desafiou-te'), findsOneWidget);
      expect(find.text('Quero jogar outra vez!'), findsOneWidget);
      expect(
        find.text('10 perguntas misturadas. Tens até amanhã às 18:40.'),
        findsOneWidget,
      );
      await tocar(tester, 'Agora não');
      expect(comDesafio.recusados, ['desafio-ne']);
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(find.byType(EcraDesafioRecebido), findsNothing);
    });

    testWidgets('o × fecha sem recusar e não volta a abrir', (tester) async {
      await abrir(
        tester,
        rota: Rotas.jogar,
        extra: [repositorioAmigosProvider.overrideWithValue(comDesafio)],
      );
      await tester.tap(find.bySemanticsLabel('Fechar'));
      await esperar(tester);
      expect(comDesafio.recusados, isEmpty);
      expect(find.byType(EcraDesafioRecebido), findsNothing);
    });

    testWidgets('«Aceitar»: as 10, já com as certas dele, e o resultado', (
      tester,
    ) async {
      await abrir(
        tester,
        rota: Rotas.desafioRecebido('desafio-ne'),
        extra: [repositorioAmigosProvider.overrideWithValue(comDesafio)],
      );
      await tocar(tester, 'Aceitar');
      expect(find.byType(EcraDuelo), findsOneWidget);
      await jogarDez(tester);
      expect(find.byType(EcraFimDuelo), findsOneWidget);
      expect(find.text('Batalha com Nelson'), findsOneWidget);
      expect(find.text('Ganhaste!'), findsOneWidget);
    });

    testWidgets('um desafio que já acabou', (tester) async {
      await abrir(tester, rota: Rotas.desafioRecebido('outro'));
      expect(find.text('Este desafio já acabou'), findsOneWidget);
      await tocar(tester, 'Voltar a Jogar');
      expect(find.byType(EcraJogar), findsOneWidget);
    });
  });

  test('o prazo do desafio diz hoje, amanhã ou o dia', () {
    final agora = DateTime(2026, 12, 20, 10);
    expect(
      RegrasDesafio.prazo(DateTime(2026, 12, 20, 18, 5), agora),
      'hoje às 18:05',
    );
    expect(
      RegrasDesafio.prazo(DateTime(2026, 12, 21, 18, 40), agora),
      'amanhã às 18:40',
    );
    expect(
      RegrasDesafio.prazo(DateTime(2026, 12, 23, 9, 0), agora),
      'dia 23 às 09:00',
    );
  });
}

/// Os amigos não chegam (sem rede).
class _AmigosQueFalham implements RepositorioAmigos {
  var pedidos = 0;

  @override
  Future<List<Amigo>> amigos() async {
    pedidos++;
    throw Exception('sem rede');
  }

  @override
  Future<Desafio> desafiar(Amigo amigo, String frase) =>
      Completer<Desafio>().future;

  @override
  Future<List<Desafio>> recebidos() async => const [];

  @override
  Future<void> recusar(String desafio) async {}

  @override
  Future<void> tirar(String pessoa) async {}

  @override
  Future<void> bloquear(Jogador pessoa, {DateTime? desde}) async {}

  @override
  Future<List<Bloqueada>> bloqueadas() async => const [];

  @override
  Future<EntreNos> entreNos(String pessoa) async => EntreNos.nenhum;

  @override
  Future<void> desbloquear(String pessoa) async {}

  @override
  Future<void> denunciar(String pessoa) async {}
}
