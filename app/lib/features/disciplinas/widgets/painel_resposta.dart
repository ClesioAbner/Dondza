import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/ronda.dart';
import 'linha_correcao.dart';

/// O que aparece por cima do botão nas perguntas (Q_xxx, treino e lição do
/// Caminho), com o Dondo a reagir:
/// - antes de verificar, nada; ao fim de [esperaPensar] sem tocar em nada,
///   o Dondo a pensar e «Pensa com calma.»;
/// - resposta certa: o Dondo feliz e «Certo!»;
/// - resposta errada: o Dondo triste, «A certa é: …» e a explicação.
///
/// O leitor de ecrã anuncia o texto; o Dondo é decorativo.
class PainelResposta extends StatefulWidget {
  const PainelResposta({super.key, required this.ronda});

  final Ronda ronda;

  /// Quanto tempo sem tocar até o Dondo começar a pensar.
  static const esperaPensar = Duration(seconds: 20);

  @override
  State<PainelResposta> createState() => _EstadoPainelResposta();
}

class _EstadoPainelResposta extends State<PainelResposta> {
  Timer? _relogio;
  var _demorou = false;

  @override
  void initState() {
    super.initState();
    _acertarRelogio();
  }

  @override
  void didUpdateWidget(PainelResposta antigo) {
    super.didUpdateWidget(antigo);
    final antes = antigo.ronda;
    final agora = widget.ronda;
    // Outra pergunta, outra escolha ou já verificada: o tempo conta de novo.
    if (antes.indice != agora.indice ||
        antes.escolhida != agora.escolhida ||
        antes.verificada != agora.verificada) {
      _acertarRelogio();
    }
  }

  void _acertarRelogio() {
    _relogio?.cancel();
    _demorou = false;
    if (widget.ronda.verificada) return;
    _relogio = Timer(PainelResposta.esperaPensar, () {
      if (mounted) setState(() => _demorou = true);
    });
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ronda = widget.ronda;
    final correcao = ronda.correcao;
    final reaccao = switch (correcao) {
      null when _demorou => _Reaccao(
        mascote: 'masc_pensa.png',
        titulo: 'Pensa com calma.',
        detalhe: 'Lê a pergunta outra vez e escolhe uma opção.',
        fundo: context.cores.superficie,
        cor: context.cores.texto,
      ),
      null => null,
      _ when correcao.certa => _Reaccao(
        mascote: 'masc_boa.png',
        titulo: 'Certo!',
        fundo: context.cores.verdeCerto,
        cor: context.cores.verdeEscuro,
      ),
      _ => _Reaccao(
        mascote: 'masc_ups.png',
        titulo: 'A certa é: ${ronda.atual.opcoes[correcao.indiceCerto]}',
        detalhe: correcao.explicacao,
        fundo: context.cores.laranjaFundo,
        cor: context.cores.laranjaTexto,
      ),
    };
    // Vazio, ocupa o mesmo que a linha de correcção (as capturas não mudam).
    if (reaccao == null) return const LinhaCorrecao(texto: '', certa: false);
    return KeyedSubtree(
      key: ValueKey(reaccao.mascote),
      child: reaccao.surgir(context),
    );
  }
}

/// O cartão de cor com o Dondo à esquerda e o texto à direita.
class _Reaccao extends StatelessWidget {
  const _Reaccao({
    required this.mascote,
    required this.titulo,
    required this.fundo,
    required this.cor,
    this.detalhe,
  });

  final String mascote;
  final String titulo;
  final String? detalhe;
  final Color fundo;
  final Color cor;

  static const _tamanhoDondo = 64.0;

  /// Uma explicação longa (ou a letra grande) não empurra o botão para
  /// fora do ecrã: o texto passa a deslizar.
  static const _alturaMaxima = 0.4;

  @override
  Widget build(BuildContext context) {
    final detalhe = this.detalhe;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _alturaMaxima,
      ),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(Raio.cartao),
      ),
      child: Row(
        children: [
          Imagem(mascote, largura: _tamanhoDondo, altura: _tamanhoDondo),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              liveRegion: true,
              container: true,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: context.letra.seccao.copyWith(color: cor),
                    ),
                    if (detalhe != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        detalhe,
                        style: context.letra.apoio.copyWith(
                          fontSize: 14,
                          height: 1.35,
                          color: context.cores.texto,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
