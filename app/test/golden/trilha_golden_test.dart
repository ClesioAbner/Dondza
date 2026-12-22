import 'package:dondza/app/routes.dart';
import 'package:dondza/core/progress/guest_progress.dart';
import 'package:dondza/core/progress/streak.dart';
import 'package:dondza/core/progress/trail_position.dart';
import 'package:dondza/core/trail_level.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/guest.dart';
import '../support/screenshot.dart';

/// Capturas da trilha nos três níveis e do X02, com o estado dos PNG.
void main() {
  setUpAll(loadAppFonts);

  final week = [for (var d = 14; d <= 20; d++) DateTime(2026, 12, d)];
  final sevenDays = Streak(
    days: 7,
    best: 7,
    lastDay: week.last,
    playedDays: week,
  );

  Future<void> pumpTrail(WidgetTester tester, GuestProgress progress) async {
    await pumpDondza(
      tester,
      AppRoutes.trilha,
      overrides: guest(progress: progress),
    );
    await settleImages(tester);
  }

  testWidgets('T02 Iniciante (convidado)', (tester) async {
    await pumpTrail(
      tester,
      const GuestProgress(
        xp: 40,
        firstLessonDone: true,
        trail: TrailPosition(step: 1),
      ),
    );
    await expectScreen('T02_TrilhaConvidado');
  });

  testWidgets('T01 Médio', (tester) async {
    await pumpTrail(
      tester,
      GuestProgress(
        xp: 1140,
        streak: sevenDays,
        trail: const TrailPosition(level: TrailLevel.medio, step: 2),
      ),
    );
    await expectScreen('T01_Trilha');
  });

  testWidgets('T03 Difícil', (tester) async {
    await pumpTrail(
      tester,
      GuestProgress(
        xp: 1140,
        streak: sevenDays,
        trail: const TrailPosition(level: TrailLevel.dificil, step: 1),
      ),
    );
    await expectScreen('T03_TrilhaDificil');
  });

  testWidgets('X02 Nível novo', (tester) async {
    await pumpDondza(
      tester,
      AppRoutes.novoNivel,
      overrides: guest(
        progress: const GuestProgress(
          trail: TrailPosition(level: TrailLevel.dificil),
        ),
      ),
    );
    await settleImages(tester);
    await expectScreen('X02_NovoNivel');
  });
}
