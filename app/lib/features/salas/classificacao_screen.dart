import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../design/design.dart';
import '../estudo/widgets/redirecionar.dart';
import '../jogar/acoes_pessoa.dart';
import 'controlador_jogo_grupo.dart';
import 'data/repositorio_salas.dart';
import 'domain/jogo_grupo.dart';
import 'widgets/lista_classificacao.dart';

/// A classificação da sala (`10-classificacao-da-sala`): quem ganhou, por
/// certas, com a tua linha a menta. «Jogar outra vez» volta à sala com
/// quem ficou; «Sair da sala» (e o ×) pergunta primeiro. Quem jogou na
/// mesma sala fica amigo: tocar numa pessoa abre as opções dela. Também
/// serve o Duelo de bandeiras a quatro.
class EcraClassificacao extends ConsumerWidget {
  const EcraClassificacao({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partida = ref.watch(controladorJogoGrupoProvider);
    if (partida == null || !partida.terminada) {
      return const Redirecionar(Rotas.jogar);
    }
    final origem = partida.origem;
    final classificacao = partida.classificacao;
    final primeiros = classificacao.where((c) => c.lugar == 1).toList();
    final titulo = primeiros.length > 1
        ? 'Empate!'
        : primeiros.single.jogador.souEu
        ? 'Ganhaste!'
        : '${primeiros.single.jogador.nome} ganhou';

    final String subtitulo;
    final VoidCallback deNovo;
    final VoidCallback sair;
    final String textoSair;
    switch (origem) {
      case JogoDaSala(:final codigo):
        final anfitriao = ref.watch(salaProvider(codigo)).value?.anfitriao;
        final perfil = ref.watch(contaProvider).perfil;
        final nome = anfitriao == null
            ? null
            : anfitriao.souEu
            ? perfil?.primeiroNome ?? anfitriao.nome
            : anfitriao.nome;
        subtitulo = nome == null ? 'Sala' : 'Sala de $nome';
        deNovo = () => context.go(Rotas.sala(codigo));
        textoSair = 'Sair da sala';
        sair = () async {
          final saiu = await confirmarNaFolha(
            context,
            titulo: 'Queres sair da sala?',
            texto: 'Podes voltar com o código, se ainda houver lugar.',
            ficar: 'Ficar na sala',
            sair: 'Sair',
          );
          if (!saiu || !context.mounted) return;
          unawaited(
            ref.read(repositorioSalasProvider).sair(codigo).catchError((_) {}),
          );
          context.go(Rotas.jogar);
        };
      case DueloBandeiras():
        subtitulo = origem.nome;
        deNovo = () => context.go(Rotas.dueloBandeiras);
        textoSair = 'Voltar a Jogar';
        sair = () => context.go(Rotas.jogar);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) sair();
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CabecaResultado(
              cor: CorCabeca.passou,
              subtitulo: subtitulo,
              titulo: titulo,
              dondo: EstadoDondo.festeja,
              onFechar: sair,
            ),
            Expanded(
              child: ListaQueEsbate(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: ListaClassificacao(
                    classificacao: classificacao,
                    onPessoa: (pessoa) async {
                      final accao = await opcoesDaPessoa(
                        context,
                        ref,
                        pessoa,
                        amigos: true,
                      );
                      if (accao == AccaoPessoa.desafiar && context.mounted) {
                        unawaited(context.push(Rotas.desafiar(pessoa.id)));
                      }
                    },
                  ),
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
                    Botao('Jogar outra vez', onTap: deNovo),
                    const SizedBox(height: 6),
                    Botao.texto(textoSair, onTap: sair),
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
