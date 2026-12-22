import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/progress/posicao_trilha.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/sequencia.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/convidado.dart';

/// Capturas do perfil (E21–E29, H43, H44), para comparar com
/// `dondza-design/screenshots/`. A Ana do design: nível 7 (3320 XP),
/// 7 dias seguidos, Google e número ligados.
void main() {
  setUpAll(loadAppFonts);

  final ana = RepositorioContaFalso.sample.copyWith(phone: '841230000');
  final progress = ProgressoConvidado(
    xp: 3320,
    firstLessonDone: true,
    trail: const PosicaoTrilha(step: 3),
    streak: Sequencia(days: 7, best: 7, lastDay: testNow),
  );

  Future<void> open(WidgetTester tester, String route) async {
    await pumpDondza(
      tester,
      route,
      overrides: guest(progress: progress, profile: ana),
    );
    await settleImages(tester);
  }

  const screens = {
    Rotas.perfil: 'E21_Perfil',
    Rotas.medalhas: 'E22_Medalhas',
    Rotas.estatisticas: 'E23_Progresso',
    Rotas.definicoes: 'E24_Definicoes',
    Rotas.poupancaDados: 'E25_Dados',
    Rotas.notificacoes: 'E26_Notificacoes',
    Rotas.contaSeguranca: 'E27_Conta',
    Rotas.editarPerfil: 'E28_EditarPerfil',
    Rotas.privacidade: 'E29_Privacidade',
    Rotas.contaApagada: 'H44_ContaApagada',
  };

  for (final MapEntry(key: route, value: id) in screens.entries) {
    testWidgets(id, (tester) async {
      await open(tester, route);
      await expectScreen(id);
    });
  }

  testWidgets('H43 Apagar conta (confirmado)', (tester) async {
    await open(tester, Rotas.apagarConta);
    await tester.tap(
      find.text('Percebo que a conta e os dados são apagados para sempre.'),
    );
    await settleImages(tester);
    await expectScreen('H43_ApagarConta');
  });
}
