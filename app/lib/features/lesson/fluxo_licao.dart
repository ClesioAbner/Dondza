import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/progress/controlador_progresso.dart';
import '../trail/providers_trilha.dart';
import 'controlador_licao.dart';
import 'domain/licao.dart';
import 'domain/pergunta.dart';
import 'domain/sessao_licao.dart';

/// Liga o [ControladorLicao] à navegação: cada passo da lição leva ao
/// ecrã certo (B10, B14, B15, B11, B12, B13, X03).
class FluxoLicao {
  const FluxoLicao(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  ControladorLicao get _lesson => ref.read(controladorLicaoProvider.notifier);

  /// Rota de cada formato de pergunta.
  static String routeFor(TipoPergunta type) => switch (type) {
    TipoPergunta.multipleChoice => Rotas.pergunta,
    TipoPergunta.trueFalse => Rotas.verdadeiroFalso,
    TipoPergunta.fillBlank => Rotas.completar,
  };

  /// Começa a próxima lição. Sem vidas, abre o X03.
  Future<void> start({bool practice = false}) async {
    final noLives = ref.read(progressoProvider).lives.isEmpty;
    if (!practice && noLives) {
      context.go(Rotas.semVidas);
      return;
    }
    final upcoming = await ref.read(proximaLicaoProvider.future);
    await _lesson.start(practice ? upcoming.asPractice() : upcoming);
    final session = ref.read(controladorLicaoProvider);
    if (session != null && context.mounted) {
      context.go(routeFor(session.question.type));
    }
  }

  /// «Verificar»: mostra o B11 ou o B12, com vibração.
  void check() {
    _lesson.check();
    final correct =
        ref.read(controladorLicaoProvider)?.phase == FaseResposta.correct;
    if (correct) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    context.go(correct ? Rotas.certo : Rotas.errado);
  }

  /// «Continuar» no painel de feedback.
  void next() {
    switch (_lesson.next()) {
      case PassoLicao.nextQuestion:
        final session = ref.read(controladorLicaoProvider)!;
        // Na revisão a pergunta seguinte já vem respondida (B12).
        context.go(
          session.answered ? Rotas.errado : routeFor(session.question.type),
        );
      case PassoLicao.finished:
        context.go(Rotas.resultado);
      case PassoLicao.outOfLives:
        context.go(Rotas.semVidas);
      case PassoLicao.reviewed:
        context.go(Rotas.batalhas);
    }
  }

  /// O «x» ou o botão de voltar: sai para a trilha (ou, numa revisão de
  /// batalha, para a lista de batalhas, K01).
  void exit() {
    final review = ref.read(controladorLicaoProvider)?.isReview ?? false;
    _lesson.quit();
    context.go(review ? Rotas.batalhas : Rotas.trilha);
  }

  /// K05 «Rever»: abre a revisão já começada no painel do erro (B12).
  void review(Licao lesson, List<int?> choices) {
    _lesson.review(lesson, choices);
    if (ref.read(controladorLicaoProvider) != null) context.go(Rotas.errado);
  }

  /// Os corações abrem o X03 por cima da lição.
  void openLives() => context.push(Rotas.semVidas);
}
