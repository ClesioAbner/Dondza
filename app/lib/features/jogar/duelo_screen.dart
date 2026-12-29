import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../disciplinas/domain/pergunta_quiz.dart';
import '../disciplinas/widgets/foto_pergunta.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_duelo.dart';
import 'domain/duelo.dart';
import 'widgets/placar_duelo.dart';
import 'widgets/relogio_pergunta.dart';

/// Duelo: 7 perguntas de 15 segundos contra o adversário, com o placar em
/// cima. Escolher → Verificar → certa ou errada → Continuar. Se o tempo
/// acaba, a pergunta conta como errada. Depois da última, a VitoriaB.
class EcraDuelo extends ConsumerStatefulWidget {
  const EcraDuelo({super.key});

  @override
  ConsumerState<EcraDuelo> createState() => _EstadoDuelo();
}

class _EstadoDuelo extends ConsumerState<EcraDuelo>
    with RelogioPergunta<EcraDuelo> {
  ControladorDuelo get _controlador =>
      ref.read(controladorDueloProvider.notifier);

  /// Manda a resposta; sem rede, avisa e deixa tentar outra vez.
  Future<void> _responder(Future<void> Function() resposta) async {
    try {
      await resposta();
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
  }

  void _continuar(PartidaDuelo partida) {
    _controlador.seguinte();
    if (partida.ultima) context.go(Rotas.fimDuelo);
  }

  void _sair() {
    pararRelogio();
    _controlador.sair();
    context.voltarOuIr(Rotas.jogar);
  }

  @override
  Widget build(BuildContext context) {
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
    final escolher = partida.respondida ? null : _controlador.escolher;
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 0, Margem.ecra, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PlacarDuelo(partida: partida, segundos: restantes, onSair: _sair),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    // Uma pergunta nova entra de novo.
                    key: ValueKey(pergunta.id),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 36),
                      Semantics(
                        header: true,
                        child: Text(pergunta.enunciado, style: Letra.pergunta),
                      ).entrar(context),
                      // Um lugar de Moçambique, nas perguntas misturadas.
                      if (pergunta.forma == FormaPergunta.fotografia &&
                          pergunta.imagem != null) ...[
                        const SizedBox(height: 16),
                        FotoPergunta(
                          foto: pergunta.imagem!,
                          credito: pergunta.credito,
                        ),
                        const SizedBox(height: 20),
                      ] else
                        const SizedBox(height: 32),
                      for (final (i, opcao) in pergunta.opcoes.indexed) ...[
                        if (i > 0) const SizedBox(height: 12),
                        OpcaoResposta(
                          texto: opcao,
                          estado: partida.estadoDe(i),
                          onTap: escolher == null ? null : () => escolher(i),
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (partida.esgotada) ...[
                Text(
                  'O tempo acabou.',
                  textAlign: TextAlign.center,
                  style: Letra.seccao.copyWith(color: Cor.laranja),
                ),
                const SizedBox(height: 12),
              ],
              if (partida.respondida)
                Botao(
                  'Continuar',
                  relevo: true,
                  onTap: () => _continuar(partida),
                )
              else
                Botao(
                  'Verificar',
                  onTap: partida.escolhida == null
                      ? null
                      : () => _responder(_controlador.verificar),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O estado de cada opção para o desenho: escolhida antes de responder;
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
