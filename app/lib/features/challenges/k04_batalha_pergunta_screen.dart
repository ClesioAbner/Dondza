import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/catalog/tema.dart';
import '../../core/widgets/componentes.dart';
import 'controlador_partida.dart';
import 'domain/partida.dart';
import 'fluxo_batalha.dart';
import 'widgets/avatar_pessoa.dart';
import 'widgets/com_partida.dart';
import 'widgets/opcao_batalha.dart';
import 'widgets/placar_batalha.dart';

/// K04 · Pergunta da batalha: o placar, o relógio de 15 s, a pergunta, as
/// quatro opções e as ajudas. Responder (ou acabar o tempo) abre o K08.
class EcraBatalhaPergunta extends ConsumerWidget {
  const EcraBatalhaPergunta({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ComPartida(
      // Cada ronda tem o seu relógio: a chave recomeça-o (ex.: «Saltar»).
      builder: (match) => _Ronda(key: ValueKey(match.played), match: match),
    );
  }
}

class _Ronda extends ConsumerStatefulWidget {
  const _Ronda({super.key, required this.match});

  final Partida match;

  @override
  ConsumerState<_Ronda> createState() => _EstadoRonda();
}

class _EstadoRonda extends ConsumerState<_Ronda>
    with SingleTickerProviderStateMixin {
  late int _total = widget.match.roundSeconds;
  // O relógio é do jogo, não é decoração: com movimento reduzido o Flutter
  // encurtava-o (`AnimationBehavior.normal`), por isso fica `preserve`.
  late final _clock = AnimationController(
    vsync: this,
    duration: Duration(seconds: _total),
    animationBehavior: AnimationBehavior.preserve,
  );
  var _done = false;

  FluxoBatalha get _flow => FluxoBatalha(context, ref);

  double get _elapsed => _clock.value * _total;

  @override
  void initState() {
    super.initState();
    _clock
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _answer(null);
      })
      ..forward();
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _answer(int? choice) {
    if (_done) return;
    _done = true;
    _clock.stop();
    _flow.answer(choice, _elapsed.ceil().clamp(1, _total));
  }

  /// +10 s: o relógio continua de onde estava, com mais tempo.
  void _moreTime() {
    final elapsed = _elapsed;
    ref.read(partidaProvider.notifier).moreTime();
    _total = ref.read(partidaProvider)!.roundSeconds;
    _clock
      ..duration = Duration(seconds: _total)
      ..forward(from: elapsed / _total);
  }

  void _skip() {
    if (_done) return;
    _done = true;
    _clock.stop();
    _flow.skip();
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final category = ref
        .watch(catalogoTemasProvider)
        .value
        ?.byId(match.category);
    final question = match.question;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _flow.exit();
      },
      child: Ecra(
        actionGap: 28,
        action: _Ajudas(
          match: match,
          onFiftyFifty: ref.read(partidaProvider.notifier).fiftyFifty,
          onMoreTime: _moreTime,
          onSkip: _skip,
        ),
        body: Padding(
          // Topo a 20 dp no HTML (12 aqui), a 20 dp dos lados; o resto a 24.
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedBuilder(
                animation: _clock,
                builder: (_, _) => PlacarBatalha(
                  me: (
                    avatar: const AvatarEu(size: 40),
                    name: nomeEu(ref),
                    score: match.myScore,
                  ),
                  them: (
                    avatar: AvatarPessoa(match.opponent, size: 40),
                    name: match.opponent.name,
                    score: match.theirScore,
                  ),
                  timer: RelogioRonda(
                    seconds: (_total - _elapsed).ceil(),
                    fraction: 1 - _clock.value,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Rondas(played: match.played, rounds: match.rounds),
                    const SizedBox(height: 16),
                    _Rotulo(category: category, match: match),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(
                        question.text,
                        style: Tipografia.title.copyWith(
                          fontSize: 25,
                          height: 1.25,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.25,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _JaRespondeu(
                        name: match.opponent.withArticleCapitalized,
                      ),
                    ),
                    for (final (i, option) in question.options.indexed) ...[
                      const SizedBox(height: 10),
                      OpcaoBatalha(
                        letter: String.fromCharCode(65 + i),
                        text: option,
                        removed: match.removed.contains(i),
                        onTap: () => _answer(i),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 7 barras de 6 dp: verdes as rondas já jogadas.
class _Rondas extends StatelessWidget {
  const _Rondas({required this.played, required this.rounds});

  final int played;
  final int rounds;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        spacing: 4,
        children: [
          for (var i = 0; i < rounds; i++)
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: i < played
                      ? Cores.primary
                      : Cores.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ícone do tema e «CULTURA  RONDA 3 DE 7» (ou «ÚLTIMA RONDA»).
class _Rotulo extends StatelessWidget {
  const _Rotulo({required this.category, required this.match});

  final Tema? category;
  final Partida match;

  @override
  Widget build(BuildContext context) {
    final round = match.played + 1;
    final name = category?.shortName.toUpperCase() ?? '';
    final which = match.lastRound
        ? 'ÚLTIMA RONDA, $round DE ${match.rounds}'
        : 'RONDA $round DE ${match.rounds}';
    return Row(
      spacing: 8,
      children: [
        if (category case final category?)
          Image.asset(category.icon, width: 24, height: 24),
        Expanded(child: TituloSeccao('$name $which', top: 0)),
      ],
    );
  }
}

/// Etiqueta laranja «O Beto já respondeu».
class _JaRespondeu extends StatelessWidget {
  const _JaRespondeu({required this.name});

  /// Com o artigo, em maiúscula (ex.: «O Beto»).
  final String name;

  @override
  Widget build(BuildContext context) {
    final text = '$name já respondeu';
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Cores.accentContainer,
        borderRadius: BorderRadius.circular(Raios.l),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Cores.accent,
              shape: BoxShape.circle,
            ),
          ),
          Text(
            text,
            style: Tipografia.bodySmall.copyWith(
              height: 1.2,
              color: Cores.onAccentContainer,
            ),
          ),
        ],
      ),
    );
  }
}

/// As três ajudas, com quantas restam.
class _Ajudas extends StatelessWidget {
  const _Ajudas({
    required this.match,
    required this.onFiftyFifty,
    required this.onMoreTime,
    required this.onSkip,
  });

  final Partida match;
  final VoidCallback onFiftyFifty;
  final VoidCallback onMoreTime;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final help = match.powerUps;
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: BotaoAjuda(
            label: '50:50',
            detail: 'tira duas',
            count: help.fiftyFifty,
            onTap: match.removed.isEmpty ? onFiftyFifty : null,
          ),
        ),
        Expanded(
          child: BotaoAjuda(
            label: '+10 s',
            detail: 'mais tempo',
            count: help.moreTime,
            onTap: onMoreTime,
          ),
        ),
        Expanded(
          child: BotaoAjuda(
            label: 'Saltar',
            detail: 'sem perder',
            count: help.skip,
            onTap: onSkip,
          ),
        ),
      ],
    );
  }
}
