import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/dondo.dart';
import '../../core/motion/animar.dart';
import '../../core/motion/efeitos_festa.dart';
import '../../core/motion/efeitos_mascote.dart';
import '../../core/widgets/componentes.dart';
import 'controlador_desafios.dart';
import 'controlador_partida.dart';
import 'domain/partida.dart';
import 'fluxo_batalha.dart';
import 'widgets/avatar_pessoa.dart';
import 'widgets/com_partida.dart';
import 'widgets/confetes.dart';
import 'widgets/pontos_rondas.dart';

/// K05 · Resultado da batalha: o placar final, ronda a ronda, o XP ganho
/// e a revanche. Guarda o resultado uma vez, ao abrir.
class EcraBatalhaResultado extends ConsumerStatefulWidget {
  const EcraBatalhaResultado({super.key});

  @override
  ConsumerState<EcraBatalhaResultado> createState() => _EstadoResultado();
}

class _EstadoResultado extends ConsumerState<EcraBatalhaResultado> {
  @override
  void initState() {
    super.initState();
    // Fora do build: guardar muda outros providers.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(partidaProvider.notifier).record().ignore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final flow = FluxoBatalha(context, ref);
    return ComPartida(
      builder: (match) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) flow.exit();
        },
        child: Ecra(
          action: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Botao(
                  label: 'Nova batalha',
                  variant: TipoBotao.secondary,
                  onPressed: flow.quick,
                ),
              ),
              Expanded(
                child: Botao(
                  label: 'Revanche',
                  onPressed: () => flow.challenge(
                    match.opponent.id,
                    category: match.category,
                  ),
                ),
              ),
            ],
          ),
          body: SizedBox(
            height: 564,
            child: Stack(
              children: [
                if (match.won)
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Confetes(),
                  ),
                Positioned(
                  left: 10,
                  top: 8,
                  child: BotaoIcone(
                    icon: Icones.close,
                    semanticLabel: 'Fechar',
                    onPressed: flow.exit,
                  ),
                ),
                Positioned(
                  right: 16,
                  top: 8,
                  child: BotaoIcone(
                    icon: Icones.share,
                    iconSize: 22,
                    semanticLabel: 'Partilhar resultado',
                    onPressed: () => showComingSoon(context),
                  ),
                ),
                // Posições do HTML, menos os 8 dp acima da barra de estado.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 36,
                  child: Center(child: _Mascote(match: match)),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  top: 214,
                  child: _Titulo(match: match),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  top: 304,
                  child: _Rondas(match: match),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  top: 432,
                  child: _Numeros(match: match),
                ),
                if (match.mistakes > 0)
                  Positioned(
                    left: 24,
                    right: 24,
                    top: 520,
                    child: _Rever(mistakes: match.mistakes),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// O Dondo: com o troféu a saltar se ganhaste.
class _Mascote extends StatelessWidget {
  const _Mascote({required this.match});

  final Partida match;

  @override
  Widget build(BuildContext context) {
    final pose = match.won
        ? PoseDondo.trofeu
        : (match.lost ? PoseDondo.ups : PoseDondo.boa);
    return Dondo(
      pose,
      size: 170,
    ).dzAnimate(context, delay: Movimento.mascotJumpDelay).dzJump();
  }
}

/// «Ganhaste 5–3!» e «Contra o Beto, em Cultura».
class _Titulo extends ConsumerWidget {
  const _Titulo({required this.match});

  final Partida match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final score = '${match.myScore}–${match.theirScore}';
    final category = ref
        .watch(catalogoTemasProvider)
        .value
        ?.byId(match.category)
        .shortName;
    return Column(
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            match.won
                ? 'Ganhaste $score!'
                : match.lost
                ? 'Perdeste $score'
                : 'Empate $score',
            textAlign: TextAlign.center,
            style: Tipografia.headline.copyWith(
              fontSize: 40,
              height: 1,
              letterSpacing: -0.8,
              color: match.won ? Cores.primary : Cores.onSurface,
            ),
          ).dzAnimate(context).dzUp(),
        ),
        Text(
          [
            'Contra ${match.opponent.withArticle}',
            if (category != null) 'em $category',
          ].join(', '),
          textAlign: TextAlign.center,
          style: Tipografia.body.copyWith(
            height: 1.2,
            color: Cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// As rondas dos dois, com borda `outlineVariant`.
class _Rondas extends ConsumerWidget {
  const _Rondas({required this.match});

  final Partida match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raios.xl),
        border: Border.all(color: Cores.outlineVariant),
      ),
      child: Column(
        spacing: 10,
        children: [
          PontosRondas(
            avatar: const AvatarEu(size: 32),
            name: nomeEu(ref),
            answers: match.mine,
          ),
          PontosRondas(
            avatar: AvatarPessoa(match.opponent, size: 32),
            name: match.opponent.name,
            // As rondas saltadas não contam para nenhum dos dois.
            answers: [
              for (final (i, a) in match.mine.indexed)
                a == null ? null : match.theirs[i],
            ],
          ),
        ],
      ),
    );
  }
}

/// XP ganho, vitória (ou derrota) e vitórias seguidas.
class _Numeros extends ConsumerWidget {
  const _Numeros({required this.match});

  final Partida match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(desafiosProvider).value?.streak ?? 0;
    return CartaoNumeros(
      large: false,
      items: [
        (value: '+${match.xp}', label: 'XP', flame: false),
        if (match.won)
          (value: '+1', label: 'vitória', flame: false)
        else if (match.lost)
          (value: '+1', label: 'derrota', flame: false)
        else
          (value: '+0', label: 'vitórias', flame: false),
        (value: '$streak', label: 'seguidas', flame: true),
      ],
    );
  }
}

/// «Rever as 2 que erraste ›».
class _Rever extends ConsumerWidget {
  const _Rever({required this.mistakes});

  final int mistakes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = mistakes == 1
        ? 'Rever a que erraste'
        : 'Rever as $mistakes que erraste';
    return Tocavel(
      onTap: () => FluxoBatalha(context, ref).review(),
      semanticLabel: label,
      child: SizedBox(
        height: Tamanhos.touchMin,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            Text(
              label,
              style: Tipografia.bodyLarge.copyWith(
                fontSize: 14,
                height: 1.2,
                color: Cores.primary,
              ),
            ),
            const Icone(Icones.chevronRight, size: 18, color: Cores.primary),
          ],
        ),
      ),
    );
  }
}
