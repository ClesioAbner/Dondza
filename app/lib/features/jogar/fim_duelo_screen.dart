import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_duelo.dart';
import 'domain/duelo.dart';
import 'widgets/resumo_batalha.dart';

/// O fim da batalha (`9-ganhaste`, `9-perdeste`, `9-empate`): um só ecrã.
/// Ganha quem tiver mais certas; empate é empate, sem desempate por tempo.
/// Contra o Dondo diz-se que é treino e não conta para as batalhas ganhas.
class EcraFimDuelo extends ConsumerWidget {
  const EcraFimDuelo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partida = ref.watch(controladorDueloProvider);
    if (partida == null || !partida.terminada) {
      return const Redirecionar(Rotas.jogar);
    }
    final textos = TextosFimDuelo.de(partida);
    void voltar() => context.go(Rotas.jogar);
    // Desforra e desempate: o convite vai à mesma pessoa (ou ao Dondo).
    void outraVez() =>
        context.go(Rotas.procurar(contra: partida.adversario.id));
    final ganhou = partida.resultado == ResultadoDuelo.vitoria;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) voltar();
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CabecaResultado(
                      cor: ganhou ? CorCabeca.passou : CorCabeca.aindaNao,
                      subtitulo: textos.subtitulo,
                      titulo: textos.titulo,
                      corpo: textos.corpo,
                      dondo: ganhou ? EstadoDondo.festeja : EstadoDondo.explica,
                      pose: switch (partida.resultado) {
                        ResultadoDuelo.vitoria => null,
                        ResultadoDuelo.derrota => PoseDondo.ups,
                        ResultadoDuelo.empate => PoseDondo.boa,
                      },
                      onFechar: voltar,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      child: ResumoBatalha.duelo(partida: partida),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Botao(
                      textos.principal,
                      onTap: ganhou
                          ? () => context.go(Rotas.procurar())
                          : outraVez,
                    ),
                    const SizedBox(height: 6),
                    if (textos.rever case final rever?)
                      Botao.texto(
                        rever,
                        onTap: () => context.push(Rotas.reverBatalha),
                      )
                    else
                      Botao.texto('Voltar a Jogar', onTap: voltar),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Os textos do fim, conforme o resultado. Nomes sem artigo («Nelson
/// ganhou»); o Dondo é a excepção («O Dondo ganhou»).
class TextosFimDuelo {
  const TextosFimDuelo({
    required this.subtitulo,
    required this.titulo,
    required this.corpo,
    required this.principal,
    this.rever,
  });

  factory TextosFimDuelo.de(PartidaDuelo partida) {
    final outro = partida.adversario;
    final falhadas = partida.erradas.length;
    return TextosFimDuelo(
      subtitulo: outro.bot ? 'Treino com o Dondo' : 'Batalha com ${outro.nome}',
      titulo: switch (partida.resultado) {
        ResultadoDuelo.vitoria => 'Ganhaste!',
        ResultadoDuelo.derrota =>
          outro.bot ? 'O Dondo ganhou' : '${outro.nome} ganhou',
        ResultadoDuelo.empate => 'Empate!',
      },
      corpo: '${partida.pontosTu} contra ${partida.pontosAdversario}',
      principal: switch (partida.resultado) {
        ResultadoDuelo.vitoria => 'Jogar outra vez',
        ResultadoDuelo.derrota => 'Quero desforra',
        ResultadoDuelo.empate => 'Desempatar',
      },
      // Quem perdeu pode rever as que falhou.
      rever: partida.resultado == ResultadoDuelo.derrota && falhadas > 0
          ? (falhadas == 1
                ? 'Rever a que falhei'
                : 'Rever as $falhadas que falhei')
          : null,
    );
  }

  /// «Batalha com Nelson».
  final String subtitulo;

  /// «Ganhaste!», «Nelson ganhou», «Empate!».
  final String titulo;

  /// «7 contra 5».
  final String corpo;

  /// O botão cheio: «Jogar outra vez», «Quero desforra», «Desempatar».
  final String principal;

  /// «Rever as 5 que falhei», só depois de perder.
  final String? rever;
}
