import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/dondo.dart';
import '../../core/movimento.dart';
import '../../core/nivel_trilha.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/widgets/componentes.dart';
import 'controlador_licao.dart';
import 'domain/sessao_licao.dart';
import 'widgets/cartao_sequencia.dart';
import 'widgets/estatisticas_resultado.dart';

/// B13 · Lição completa: o Dondo em festa, XP, precisão, tempo e sequência.
class EcraLicaoCompleta extends ConsumerWidget {
  const EcraLicaoCompleta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(
      controladorLicaoProvider.select((session) => session?.result),
    );
    if (result == null) return const SizedBox.shrink();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Rotas.trilha);
      },
      child: Ecra(
        body: ResumoLicao(result: result),
        action: Botao(
          label: 'Continuar',
          onPressed: () => _continue(context, ref, result),
        ),
      ),
    );
  }

  /// Depois da primeira lição: convite para guardar (H42). Depois: o nível
  /// novo (X02) se o teste final o abriu, a sequência (X01) na primeira
  /// lição do dia, ou a trilha.
  void _continue(BuildContext context, WidgetRef ref, ResultadoLicao result) {
    final progress = ref.read(progressoProvider);
    if (!progress.savePromptSeen && !result.context.practice) {
      ref.read(progressoProvider.notifier).markSavePromptSeen();
      context.push(Rotas.guardar);
    } else if (result.unlocked == NivelTrilha.dificil) {
      context.go(Rotas.novoNivel);
    } else if (result.firstToday) {
      context.go(Rotas.sequencia);
    } else {
      context.go(Rotas.trilha);
    }
  }
}

/// Conteúdo do B13 (também fica visível por trás do H42).
class ResumoLicao extends StatelessWidget {
  const ResumoLicao({super.key, required this.result});

  final ResultadoLicao result;

  @override
  Widget build(BuildContext context) {
    final lesson = result.context;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 62),
          Center(
            child: const Dondo(
              PoseDondo.festa,
              size: Tamanhos.mascotCelebration,
            ).dzAnimate(context).dzJump(),
          ),
          const SizedBox(height: 22),
          Text(
            'Lição completa!',
            textAlign: TextAlign.center,
            style: Tipografia.display.copyWith(
              fontWeight: FontWeight.w600,
              color: Cores.primary,
            ),
          ).dzAnimate(context).dzUp(),
          const SizedBox(height: 8),
          Text(
            lesson.finalTest
                ? '${lesson.unitTitle}, teste final.'
                : '${lesson.unitTitle}, lição ${lesson.number} de ${lesson.count}.',
            textAlign: TextAlign.center,
            style: Tipografia.body.copyWith(
              height: 1.45,
              color: Cores.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 51),
          EstatisticasResultado(result: result),
          const SizedBox(height: 36),
          CartaoSequencia(days: result.streakDays),
        ],
      ),
    );
  }
}
