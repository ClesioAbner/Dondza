import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../disciplinas/domain/pergunta_quiz.dart';
import '../disciplinas/widgets/foto_pergunta.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_duelo.dart';
import 'domain/duelo.dart';
import 'widgets/relogio_pergunta.dart';
import 'widgets/topo_batalha.dart';

/// A batalha (`8-batalha`): as mesmas 10 perguntas para os dois, 15
/// segundos cada. Tocar numa resposta envia-a logo; «À espera de Nelson…»
/// até o outro responder (`8-batalha-a-espera`); depois a certa fica 1,5 s
/// à vista e segue sozinho. Sem dicas.
///
/// Sair (o botão voltar do Android) pede confirmação (`8-batalha-sair`) e
/// conta como derrota. Depois da última pergunta, o resultado.
class EcraDuelo extends ConsumerStatefulWidget {
  const EcraDuelo({super.key});

  @override
  ConsumerState<EcraDuelo> createState() => _EstadoDuelo();
}

class _EstadoDuelo extends ConsumerState<EcraDuelo>
    with RelogioPergunta<EcraDuelo> {
  ControladorDuelo get _controlador =>
      ref.read(controladorDueloProvider.notifier);

  static TextStyle _contexto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: Letra.alturaNormal,
    color: context.cores.textoSecundario,
  );

  static TextStyle _pergunta(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.2,
    color: context.cores.texto,
  );

  Future<void> _pedirSair(PartidaDuelo partida) async {
    final sair = await confirmarNaFolha(
      context,
      titulo: 'Queres sair da batalha?',
      texto: partida.adversario.bot
          ? 'É só um treino com o Dondo.'
          : 'Se saíres agora, ${partida.adversario.nome} ganha.',
      ficar: 'Continuar a jogar',
      sair: 'Sair',
      sairApaga: true,
    );
    if (!sair || !mounted) return;
    pararRelogio();
    _controlador.sair();
    context.go(Rotas.jogar);
  }

  void _responder(int opcao) {
    HapticFeedback.selectionClick();
    _controlador.responder(opcao);
  }

  @override
  Widget build(BuildContext context) {
    // Depois da última, o resultado.
    ref.listen(controladorDueloProvider, (_, partida) {
      if (partida != null && partida.terminada) {
        // O desafio que o amigo ainda não jogou: «Falta Nelson».
        context.go(partida.semAdversario ? Rotas.faltaAmigo : Rotas.fimDuelo);
      }
    });
    final partida = ref.watch(controladorDueloProvider);
    if (partida == null || partida.terminada) {
      return const Redirecionar(Rotas.jogar);
    }
    acertarRelogio(
      pergunta: partida.atual.id,
      parado: partida.respondida,
      segundos: RegrasDuelo.segundos,
      esgotar: _controlador.esgotar,
    );
    final pergunta = partida.atual;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _pedirSair(partida);
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
                child: TopoBatalha.duelo(partida: partida, segundos: restantes),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
                  child: Column(
                    // Uma pergunta nova entra de novo.
                    key: ValueKey(pergunta.id),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Pergunta ${partida.indice + 1} de ${partida.total}',
                        style: _contexto(context),
                      ),
                      const SizedBox(height: 4),
                      Semantics(
                        header: true,
                        child: Text(
                          pergunta.enunciado,
                          style: _pergunta(context),
                        ),
                      ).entrar(context),
                      // Um lugar de Moçambique, nas perguntas misturadas.
                      if (pergunta.forma == FormaPergunta.fotografia &&
                          pergunta.imagem != null) ...[
                        const SizedBox(height: 16),
                        FotoPergunta(
                          foto: pergunta.imagem!,
                          credito: pergunta.credito,
                        ),
                        const SizedBox(height: 16),
                      ] else
                        const SizedBox(height: 32),
                      Respostas(
                        opcoes: pergunta.opcoes,
                        estados: [
                          for (var i = 0; i < pergunta.opcoes.length; i++)
                            partida.estadoDe(i),
                        ],
                        onEscolher:
                            partida.escolhida == null && !partida.respondida
                            ? _responder
                            : null,
                      ),
                      const SizedBox(height: 28),
                      _Rodape(partida: partida),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Por baixo das respostas: «À espera de Nelson…» ou «O tempo acabou.».
class _Rodape extends StatelessWidget {
  const _Rodape({required this.partida});

  final PartidaDuelo partida;

  @override
  Widget build(BuildContext context) {
    final texto = partida.esgotada
        ? 'O tempo acabou.'
        : partida.aEsperar
        ? 'À espera de ${partida.adversario.nome}...'
        : null;
    if (texto == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: context.letra.corpo.copyWith(
          fontSize: 18,
          color: partida.esgotada ? Cor.perigo : context.cores.textoSecundario,
        ),
      ),
    );
  }
}

/// O estado de cada opção para o desenho: a enviada antes da correcção;
/// certa e errada depois.
extension EstadoNoDuelo on PartidaDuelo {
  EstadoOpcao estadoDe(int opcao) {
    final resposta = this.resposta;
    if (resposta == null) {
      return opcao == escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
    }
    if (opcao == resposta.indiceCerto) return EstadoOpcao.certa;
    if (opcao == resposta.escolhida) return EstadoOpcao.errada;
    return EstadoOpcao.normal;
  }
}
