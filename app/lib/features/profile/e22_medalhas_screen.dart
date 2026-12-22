import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/relogio.dart';
import '../../core/widgets/componentes.dart';
import 'domain/resumo_perfil.dart';
import 'widgets/cartao_suave.dart';
import 'widgets/com_resumo.dart';
import 'widgets/grelha_medalhas.dart';

/// E22 · Medalhas: quantas já tem, a próxima e as duas grelhas.
class EcraMedalhas extends ConsumerWidget {
  const EcraMedalhas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(relogioProvider)();
    final streak = ref.watch(progressoProvider).streak.current(now);
    return ComResumo(
      builder: (context, _, data) => EcraFormulario(
        title: 'Medalhas',
        onBack: () => context.popOrGo(Rotas.perfil),
        children: [
          const SizedBox(height: 16),
          _Contagem(data: data, streak: streak),
          const TituloSeccao('CONQUISTADAS', top: 22),
          const SizedBox(height: 14),
          GrelhaMedalhas(medals: [...data.medals.where((m) => m.earned)]),
          const TituloSeccao('POR CONQUISTAR', top: 22),
          const SizedBox(height: 14),
          GrelhaMedalhas(medals: [...data.medals.where((m) => !m.earned)]),
        ],
      ),
    );
  }
}

/// «6 de 24 medalhas», a barra e a próxima medalha de sequência.
class _Contagem extends StatelessWidget {
  const _Contagem({required this.data, required this.streak});

  final ResumoPerfil data;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final missing = (data.nextMedalDays - streak).clamp(0, data.nextMedalDays);
    return CartaoSuave(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 8,
              children: [
                Text(
                  '${data.medalsEarned}',
                  style: Tipografia.headline.copyWith(
                    fontSize: 44,
                    height: 1,
                    letterSpacing: -0.88,
                    color: Cores.primaryDark,
                  ),
                ),
                Text(
                  'de ${data.medalTotal} medalhas',
                  style: Tipografia.bodyLarge.copyWith(
                    color: Cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          BarraProgresso(
            value: data.medalsEarned / data.medalTotal,
            height: 8,
            trackColor: Cores.surface,
            fillColor: Cores.primaryDark,
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Próxima: '),
                TextSpan(
                  text: data.nextMedalName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: '. Faltam $missing.'),
              ],
            ),
            style: Tipografia.body.copyWith(fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}
