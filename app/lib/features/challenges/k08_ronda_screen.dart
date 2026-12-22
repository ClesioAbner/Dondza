import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/imagens.dart';
import '../../core/widgets/componentes.dart';
import 'domain/partida.dart';
import 'fluxo_batalha.dart';
import 'widgets/avatar_pessoa.dart';
import 'widgets/cartao_resposta.dart';
import 'widgets/com_partida.dart';

/// K08 · Resultado da ronda: quem acertou, o placar e o «Sabias?».
class EcraRonda extends ConsumerWidget {
  const EcraRonda({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flow = FluxoBatalha(context, ref);
    return ComPartida(
      builder: (match) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) flow.exit();
        },
        child: Ecra(
          action: Botao(
            label: match.finished ? 'Ver resultado final' : 'Próxima ronda',
            onPressed: flow.next,
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TopoFormulario(onBack: flow.exit),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: _Conteudo(match: match),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo({required this.match});

  final Partida match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final round = match.played - 1;
    final question = match.questions[round];
    final category = ref
        .watch(catalogoTemasProvider)
        .value
        ?.byId(match.category)
        .shortName
        .toUpperCase();
    final mine = match.mine[round] ?? false;
    final theirs = match.theirs[round];
    final myChoice = match.myChoices[round];
    final big = Tipografia.headline.copyWith(
      fontSize: 44,
      height: 1.2,
      letterSpacing: -0.88,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ['RONDA ${round + 1} DE ${match.rounds}', ?category].join(' '),
          textAlign: TextAlign.center,
          style: Tipografia.label.copyWith(
            fontWeight: FontWeight.w500,
            height: 16 / 12,
            color: Cores.primary,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            _title(mine: mine, theirs: theirs),
            textAlign: TextAlign.center,
            style: Tipografia.title.copyWith(
              fontSize: 26,
              letterSpacing: -0.26,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: '${match.myScore} a ${match.theirScore}',
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              Text(
                '${match.myScore}',
                style: big.copyWith(color: Cores.primary),
              ),
              Text(
                '–',
                style: Tipografia.title.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: Cores.onSurfaceVariant,
                ),
              ),
              Text('${match.theirScore}', style: big),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Expanded(
                child: CartaoResposta(
                  avatar: const AvatarEu(size: 32),
                  name: nomeEu(ref),
                  answer: myChoice == null
                      ? 'Sem resposta'
                      : question.options[myChoice],
                  right: mine,
                  seconds: match.mySeconds[round],
                ),
              ),
              Expanded(
                child: CartaoResposta(
                  avatar: AvatarPessoa(match.opponent, size: 32),
                  name: match.opponent.name,
                  answer: question.options[match.theirChoice(round)],
                  right: theirs,
                  seconds: match.theirSeconds[round],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Sabias(fact: question.fact),
      ],
    );
  }

  /// «Ganhaste a última ronda!», «O Beto ganhou esta ronda»…
  String _title({required bool mine, required bool theirs}) {
    final which = match.finished ? 'a última ronda' : 'esta ronda';
    final them = match.opponent.withArticle;
    return switch ((mine, theirs)) {
      (true, false) => 'Ganhaste $which!',
      (false, true) =>
        '${them[0].toUpperCase()}${them.substring(1)} '
            'ganhou $which',
      (true, true) => 'Os dois acertaram',
      (false, false) => 'Os dois erraram',
    };
  }
}

/// Cartão «SABIAS?» com o Dondo e a curiosidade da pergunta.
class _Sabias extends StatelessWidget {
  const _Sabias({required this.fact});

  final String fact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Image.asset(Imagens.mascot('boa'), width: 64, height: 64),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    'SABIAS?',
                    style: Tipografia.label.copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.44,
                      height: 1.2,
                      color: Cores.primary,
                    ),
                  ),
                  Text(
                    fact,
                    style: Tipografia.body.copyWith(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
