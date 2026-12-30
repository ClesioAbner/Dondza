/// Responder às perguntas de um lugar da Volta ao mundo como se faz no
/// ecrã, para os testes e as capturas.
library;

import 'package:dondza/features/mundo/controlador_lugar.dart';
import 'package:dondza/features/mundo/domain/lugar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'captura.dart';

ProviderContainer _contentor(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

/// A pergunta de agora de [lugar].
PerguntaLugar perguntaAtual(WidgetTester tester, String lugar) =>
    _contentor(tester)
        .read(controladorLugarProvider(lugar))
        .value!
        .sessao
        .atual;

Future<void> _tocar(WidgetTester tester, Finder alvo) async {
  await tester.ensureVisible(alvo.last);
  await tester.tap(alvo.last);
  await settleImages(tester);
}

/// Escolhe a resposta [i] da pergunta de agora (no mapa, a certa, ou outra
/// província se [i] não for a certa), sem confirmar.
Future<void> escolherNoLugar(WidgetTester tester, String lugar, int i) async {
  final p = perguntaAtual(tester, lugar);
  switch (p.tipo) {
    case TipoPerguntaLugar.mapa:
      // As províncias também se escolhem pelo leitor de ecrã; aqui, pelo
      // controlador.
      _contentor(tester)
          .read(controladorLugarProvider(lugar).notifier)
          .escolherProvincia(
            i == p.certa
                ? p.provincia!
                : (p.provincia == 'Gaza' ? 'Tete' : 'Gaza'),
          );
      await tester.pump();
    case TipoPerguntaLugar.escolhe || TipoPerguntaLugar.compara:
      await _tocar(
        tester,
        find.bySemanticsLabel(RegExp('^Fotografia ${PerguntaLugar.letra(i)}')),
      );
    case TipoPerguntaLugar.bandeira:
      await _tocar(
        tester,
        find.bySemanticsLabel(RegExp('^Bandeira, ${p.bandeiras[i].pais}')),
      );
    case TipoPerguntaLugar.perto || TipoPerguntaLugar.facto:
      await _tocar(tester, find.text(p.opcoes[i]));
  }
  await settleImages(tester);
}

/// Escolhe bem ou mal e toca em «Confirmar»; com [seguir], também em
/// «Próxima».
Future<void> responderLugar(
  WidgetTester tester,
  String lugar, {
  required bool certa,
  bool seguir = true,
}) async {
  final p = perguntaAtual(tester, lugar);
  expect(find.text(p.pergunta), findsOneWidget);
  await escolherNoLugar(
    tester,
    lugar,
    certa ? p.certa : (p.certa + 1) % p.numeroRespostas,
  );
  await _tocar(tester, find.text('Confirmar'));
  expect(find.text(certa ? 'Certa.' : 'Era ${p.nomeDaCerta}.'), findsOne);
  if (seguir) await _tocar(tester, find.text('Próxima'));
}
