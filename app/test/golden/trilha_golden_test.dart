import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/core/progress/posicao_trilha.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/sequencia.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/convidado.dart';

/// Capturas da trilha nos três níveis e do X02, com o estado dos PNG.
void main() {
  setUpAll(loadAppFonts);

  final week = [for (var d = 14; d <= 20; d++) DateTime(2026, 12, d)];
  final sevenDays = Sequencia(
    days: 7,
    best: 7,
    lastDay: week.last,
    playedDays: week,
  );

  Future<void> pumpTrail(
    WidgetTester tester,
    ProgressoConvidado progress,
  ) async {
    await pumpDondza(
      tester,
      Rotas.trilha,
      overrides: guest(progress: progress),
    );
    await settleImages(tester);
  }

  testWidgets('T02 Iniciante (convidado)', (tester) async {
    await pumpTrail(
      tester,
      const ProgressoConvidado(
        xp: 40,
        firstLessonDone: true,
        trail: PosicaoTrilha(step: 1),
      ),
    );
    await expectScreen('T02_TrilhaConvidado');
  });

  testWidgets('T01 Médio', (tester) async {
    await pumpTrail(
      tester,
      ProgressoConvidado(
        xp: 1140,
        streak: sevenDays,
        trail: const PosicaoTrilha(level: NivelTrilha.medio, step: 2),
      ),
    );
    await expectScreen('T01_Trilha');
  });

  testWidgets('T03 Difícil', (tester) async {
    await pumpTrail(
      tester,
      ProgressoConvidado(
        xp: 1140,
        streak: sevenDays,
        trail: const PosicaoTrilha(level: NivelTrilha.dificil, step: 1),
      ),
    );
    await expectScreen('T03_TrilhaDificil');
  });

  testWidgets('X02 Nível novo', (tester) async {
    await pumpDondza(
      tester,
      Rotas.novoNivel,
      overrides: guest(
        progress: const ProgressoConvidado(
          trail: PosicaoTrilha(level: NivelTrilha.dificil),
        ),
      ),
    );
    await settleImages(tester);
    await expectScreen('X02_NovoNivel');
  });
}
