import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_duelo.dart';
import 'domain/duelo.dart';
import 'widgets/resumo_batalha.dart';

/// Falta o amigo (`6-jogar/5-falta-o-amigo`): o que vê quem jogou
/// primeiro um desafio. As tuas certas, «Ainda não jogou» do lado dele e
/// até quando ele tem. O resultado sai quando os dois acabarem.
class EcraFaltaAmigo extends ConsumerWidget {
  const EcraFaltaAmigo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partida = ref.watch(controladorDueloProvider);
    final desafio = partida?.desafio;
    if (partida == null || !partida.terminada || desafio == null) {
      return const Redirecionar(Rotas.jogar);
    }
    final nome = partida.adversario.nome;
    final prazo = RegrasDesafio.prazo(
      desafio.prazo,
      ref.watch(relogioProvider)(),
    );
    void inicio() => context.go(Rotas.inicio);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) inicio();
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
                      cor: CorCabeca.aindaNao,
                      subtitulo: 'Desafio a $nome',
                      titulo: 'Já jogaste.\nFalta $nome.',
                      // Uma marca por pergunta, também as que a rede levou.
                      corpo:
                          '${partida.pontosTu} certas em ${partida.marcasTu.length}',
                      dondo: EstadoDondo.explica,
                      pose: PoseDondo.pensa,
                      onFechar: inicio,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                      child: ResumoBatalha.duelo(partida: partida),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 16),
                      child: Text(
                        'Avisamos-te quando $nome acabar. Tem até $prazo.',
                        style: context.letra.corpo.copyWith(
                          fontSize: 17,
                          height: 1.35,
                          color: context.cores.textoSecundario,
                        ),
                      ),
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
                      'Jogar com outra pessoa',
                      onTap: () => context.go(Rotas.procurar()),
                    ),
                    const SizedBox(height: 6),
                    Botao.texto('Voltar ao Início', onTap: inicio),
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
