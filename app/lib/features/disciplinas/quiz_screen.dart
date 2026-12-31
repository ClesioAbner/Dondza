import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../design/design.dart';
import 'controlador_ronda.dart';
import 'domain/fonte_ronda.dart';
import 'domain/ronda.dart';
import 'widgets/accoes_ronda.dart';
import 'widgets/corpo_pergunta.dart';
import 'widgets/fim_ronda.dart';
import 'widgets/painel_resposta.dart';

/// O jogo de uma disciplina (Q_xxx) ou de Geografia (GeoBandeira,
/// GeoEscolhe, GeoMapa, GeoCultura): escolher → Verificar → certa ou
/// errada → Continuar. No fim, a pontuação e a revisão das erradas.
class EcraQuiz extends ConsumerWidget {
  const EcraQuiz({super.key, required this.fonte, required this.voltarPara});

  final FonteRonda fonte;

  /// Para onde vão o × e «Voltar» (o menu da disciplina).
  final String voltarPara;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ronda = ref.watch(controladorRondaProvider(fonte));
    void sair() => context.voltarOuIr(voltarPara);
    return switch (ronda) {
      AsyncData(:final value) when value.terminada => FimRonda(
        ronda: value,
        onVoltar: sair,
        onJogarOutraVez: () =>
            ref.read(controladorRondaProvider(fonte).notifier).jogarOutraVez(),
      ),
      AsyncData(:final value) => Scaffold(
        backgroundColor: context.cores.cartao,
        body: SafeArea(
          child: _Pergunta(fonte: fonte, ronda: value, onSair: sair),
        ),
      ),
      AsyncError() => Scaffold(
        backgroundColor: context.cores.cartao,
        body: SafeArea(
          child: ErroCarregar(
            onTentar: () => ref.invalidate(controladorRondaProvider(fonte)),
          ),
        ),
      ),
      _ => Scaffold(
        backgroundColor: context.cores.cartao,
        body: SafeArea(
          child: EsqueletoPergunta(
            onSair: sair,
            respostas: FormaRespostas.cartoes,
          ),
        ),
      ),
    };
  }
}

class _Pergunta extends ConsumerWidget {
  const _Pergunta({
    required this.fonte,
    required this.ronda,
    required this.onSair,
  });

  final FonteRonda fonte;
  final Ronda ronda;
  final VoidCallback onSair;

  /// O × tem `margin-left: -12px`.
  static const _recuoSair = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controlador = ref.read(controladorRondaProvider(fonte).notifier);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: Margem.ecra - _recuoSair,
              right: Margem.ecra,
            ),
            child: TopoJogo(
              progresso: ronda.progresso,
              numero: ronda.indice + 1,
              total: ronda.total,
              onSair: onSair,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: CorpoPergunta(
                pergunta: ronda.atual,
                estadoDe: ronda.estadoDe,
                onEscolher: ronda.verificada ? null : controlador.escolher,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PainelResposta(ronda: ronda),
                if (ronda.verificada)
                  Botao('Continuar', onTap: controlador.seguinte)
                else
                  Botao(
                    'Verificar',
                    onTap: ronda.escolhida == null
                        ? null
                        : () => verificarComAviso(context, controlador),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
