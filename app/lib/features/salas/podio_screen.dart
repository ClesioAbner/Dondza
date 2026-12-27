import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_jogo_grupo.dart';
import 'domain/jogo_grupo.dart';
import 'widgets/podio_lugares.dart';

/// Podio: «Fim do jogo!», o troféu e os três primeiros. Serve a sala e o
/// Duelo de bandeiras (a classificação do Duelo4). «Jogar de novo» volta à
/// sala de espera, ou começa outro Duelo de bandeiras.
class EcraPodio extends ConsumerWidget {
  const EcraPodio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partida = ref.watch(controladorJogoGrupoProvider);
    if (partida == null || !partida.terminada) {
      return const Redirecionar(Rotas.jogar);
    }
    final origem = partida.origem;
    final (voltar, deNovo) = switch (origem) {
      JogoDaSala(:final codigo) => (Rotas.sala(codigo), Rotas.sala(codigo)),
      DueloBandeiras() => (Rotas.batalhas, Rotas.bandeiras),
    };
    final lugar = partida.lugarDeTu;
    return EcraPasso(
      onVoltar: () => context.go(voltar),
      filhos: [
        const SizedBox(height: 4),
        const TituloEcra('Fim do jogo!', centrado: true),
        const SizedBox(height: 10),
        SubtituloEcra(
          '${origem.nome} · ${origem.medida(partida.total)}',
          centrado: true,
        ),
        // Fora do pódio, diz-se onde ficou.
        if (lugar > 3) ...[
          const SizedBox(height: 4),
          SubtituloEcra('Ficaste em $lugar.º lugar.', centrado: true),
        ],
        const Spacer(),
        const Center(child: Imagem('ic_trofeu.png', largura: 150, altura: 150))
            .surgir(context),
        const Spacer(),
        PodioLugares(classificacao: partida.classificacao),
        const SizedBox(height: 24),
      ],
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao('Jogar de novo', relevo: true, onTap: () => context.go(deNovo)),
          const SizedBox(height: 8),
          Botao.texto('Voltar a Jogar', onTap: () => context.go(Rotas.jogar)),
        ],
      ),
    );
  }
}
