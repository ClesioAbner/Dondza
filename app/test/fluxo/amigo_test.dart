import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/features/jogar/amigo_screen.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
import 'package:dondza/features/jogar/domain/amigo.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// «Desafia um amigo» (`6-jogar/5-desafia-um-amigo`): quem te ganhou
/// primeiro, só as frases do ficheiro, «Outra frase», «Enviar desafio» e,
/// sem amigos, só «Convidar».
void main() {
  setUpAll(loadAppFonts);

  late RepositorioAmigosFalso amigos;
  late PartilhaFalsa partilha;

  setUp(() {
    amigos = RepositorioAmigosFalso();
    partilha = PartilhaFalsa();
  });

  Future<void> abrir(WidgetTester tester, {List<Override>? extra}) async {
    await pumpDondza(
      tester,
      Rotas.amigo,
      overrides: [
        ...sessao(),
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

  testWidgets('quem te ganhou a última vem primeiro, com a frase dele', (
    tester,
  ) async {
    await abrir(tester);
    final x = [
      for (final nome in ['Nelson', 'Adélia', 'Célia', 'Ivan', 'Convidar'])
        tester.getCenter(find.text(nome)).dx,
    ];
    expect(x, orderedEquals([...x]..sort()));
    expect(find.text('Nelson ganhou-te 5 a 4.'), findsOneWidget);
    expect(find.text('Para Nelson'), findsOneWidget);
    expect(find.text('Quero jogar outra vez!'), findsOneWidget);
    // A assinatura é o teu nome.
    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('«Outra frase» dá a volta às frases do grupo', (tester) async {
    await abrir(tester);
    await tocar(tester, 'Outra frase');
    expect(find.text('Agora ganho eu.'), findsOneWidget);
    await tocar(tester, 'Outra frase');
    expect(find.text('Vamos marrar juntos?'), findsOneWidget);
    await tocar(tester, 'Outra frase');
    expect(find.text('Quero jogar outra vez!'), findsOneWidget);
  });

  testWidgets('escolher outro amigo muda o resumo e as frases', (tester) async {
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

  testWidgets('«Enviar desafio» manda a frase e espera 24 horas', (
    tester,
  ) async {
    await pumpDondza(
      tester,
      Rotas.jogar,
      overrides: [
        ...sessao(),
        partilhaProvider.overrideWithValue(partilha),
        repositorioAmigosProvider.overrideWithValue(amigos),
      ],
    );
    await settleImages(tester);
    await tocar(tester, 'Com um amigo');
    await settleImages(tester);
    await tocar(tester, 'Outra frase');
    await tocar(tester, 'Enviar desafio');
    expect(amigos.enviados, [(amigo: 'ne', frase: 'Agora ganho eu.')]);
    expect(
      find.text('Desafio enviado. Fica à espera de Nelson durante 24 horas.'),
      findsOneWidget,
    );
    expect(find.byType(EcraJogar), findsOneWidget);
  });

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
  Future<bool> desafiar(Amigo amigo, String frase) => Completer<bool>().future;
}
