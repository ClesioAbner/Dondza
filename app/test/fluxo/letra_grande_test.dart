import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// Com a letra do sistema a 200 %, nenhum ecrã novo transborda (o Flutter
/// acusa «RenderFlex overflowed» como erro do teste).
void main() {
  setUpAll(loadAppFonts);

  const semConta = [
    Rotas.capa,
    '/apresentacao/1',
    '/apresentacao/2',
    '/apresentacao/3',
    Rotas.criarConta,
    Rotas.entrar,
    Rotas.esqueciPassword,
    Rotas.nome,
    Rotas.termos,
    Rotas.politicaPrivacidade,
  ];
  final comConta = [
    Rotas.inicio,
    Rotas.confirmarEmail,
    Rotas.licao('mat', NivelTrilha.iniciante, 0),
    Rotas.caminho('mat'),
    Rotas.progresso,
    Rotas.lembretes,
    Rotas.primeiroLembrete(
      depois: Rotas.caminho('mat'),
      disciplina: 'mat',
      passo: 1,
    ),
    Rotas.disciplinas,
    Rotas.disciplina('his'),
    Rotas.disciplina('geo'),
    Rotas.jogoDisciplina('his'),
    Rotas.jogoGeo('bandeira'),
    Rotas.jogoGeo('escolhe'),
    Rotas.jogar,
    // Encontra o adversário e abre o Encontrámos.
    Rotas.procurar(),
    Rotas.amigo,
    Rotas.criarSala,
    // A sala da Adélia: espera e abre o jogo.
    Rotas.sala('482915'),
    Rotas.bandeiras,
    // A Volta ao mundo.
    Rotas.mundo,
    Rotas.lugar('ilha'),
    Rotas.perguntasLugar('ilha'),
    Rotas.listaMundo('mocambique'),
    Rotas.listaMundo('asia'),
    Rotas.mapaMundo,
    Rotas.passaporte,
    Rotas.privacidade,
    Rotas.creditos,
  ];

  for (final rota in [...semConta, ...comConta]) {
    testWidgets('letra a 200 %: $rota', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpDondza(
        tester,
        rota,
        overrides: [
          ...(semConta.contains(rota) ? sessao(perfil: null) : sessao()),
          ...quizPng(),
        ],
      );
      await settleImages(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
