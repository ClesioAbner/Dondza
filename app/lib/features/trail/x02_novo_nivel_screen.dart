import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/dondo.dart';
import '../../core/movimento.dart';
import '../../core/nivel_trilha.dart';
import '../../core/widgets/componentes.dart';
import '../lesson/controlador_licao.dart';
import '../lesson/fluxo_licao.dart';
import 'widgets/bloco_vantagem.dart';
import 'widgets/emblema_nivel.dart';

/// X02 · Nível novo: aparece depois do teste final do Médio. O losango
/// com o «3» entra a crescer, com raios a rodar por trás.
class EcraNivelNovo extends ConsumerWidget {
  const EcraNivelNovo({super.key});

  static const _level = NivelTrilha.dificil;
  static const _previous = NivelTrilha.medio;

  /// Centro vertical do losango (e dos raios): 244 no HTML, menos os 8 dp
  /// de cima.
  static const _centerY = 236.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accuracy = ref.watch(
      controladorLicaoProvider.select((s) => s?.result?.accuracy),
    );
    void close() => context.go(Rotas.trilha);

    return Ecra(
      body: SizedBox(
        height: 504 + 3 * 54 + 2 * 8,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: 0,
              right: 0,
              top: _centerY - RaiosNivel.length,
              child: Center(child: RaiosNivel()),
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: _centerY - EmblemaNivel.size / 2,
              child: Center(child: EmblemaNivel(number: 3)),
            ),
            const Positioned(
              right: 18,
              top: 72,
              child: Dondo(PoseDondo.festa, size: 100),
            ),
            Positioned(
              left: 12,
              top: 8,
              child: BotaoIcone(
                icon: Icones.close,
                semanticLabel: 'Fechar',
                onPressed: close,
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 362,
              child: _Desbloqueado(accuracy: accuracy),
            ),
            const Positioned(
              left: 24,
              right: 24,
              top: 504,
              child: _Vantagens(),
            ),
          ],
        ),
      ),
      action: Botao(
        label: 'Começar o nível ${_level.label}',
        variant: TipoBotao.accent,
        onPressed: () => FluxoLicao(context, ref).start(),
      ),
    );
  }
}

/// «NÍVEL 3 DESBLOQUEADO», o título e como acabou o nível anterior.
class _Desbloqueado extends StatelessWidget {
  const _Desbloqueado({required this.accuracy});

  /// Percentagem de certas no teste final, se se souber.
  final int? accuracy;

  @override
  Widget build(BuildContext context) {
    const level = EcraNivelNovo._level;
    final previous = EcraNivelNovo._previous.label;
    final finished = accuracy == null
        ? 'Terminaste o $previous.'
        : 'Terminaste o $previous com $accuracy% certas.';
    return Column(
      spacing: 8,
      children: [
        Text(
          'NÍVEL ${level.number} DESBLOQUEADO',
          style: Tipografia.label.copyWith(
            fontWeight: FontWeight.w500,
            letterSpacing: 1.68,
            color: Cores.accent,
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            'Agora és ${level.label}!',
            textAlign: TextAlign.center,
            style: Tipografia.display.copyWith(
              fontSize: 32,
              height: 1.1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.64,
            ),
          ).dzAnimate(context).dzUp(),
        ),
        Text(
          '$finished O caminho muda a partir daqui.',
          textAlign: TextAlign.center,
          style: Tipografia.body.copyWith(color: Cores.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// As três vantagens do Difícil.
class _Vantagens extends StatelessWidget {
  const _Vantagens();

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: 8,
      children: [
        BlocoVantagem(icon: Icones.award, text: 'Perguntas ao nível de exame'),
        BlocoVantagem(icon: Icones.sparkle, text: '2× XP em cada lição'),
        BlocoVantagem(icon: Icones.swords, text: 'Batalhas de mestre'),
      ],
    );
  }
}
