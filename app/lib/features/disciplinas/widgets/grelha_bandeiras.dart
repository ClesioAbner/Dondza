import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/pergunta_quiz.dart';

/// As 4 bandeiras para tocar (GeoEscolhe), numa grelha de 2. O nome de
/// cada país é o rótulo do leitor de ecrã; depois de verificar, a certa
/// ganha um ✓ e a errada um ✗, além da cor.
class GrelhaBandeiras extends StatelessWidget {
  const GrelhaBandeiras({
    super.key,
    required this.pergunta,
    required this.estadoDe,
    required this.onEscolher,
  });

  final PerguntaQuiz pergunta;
  final EstadoOpcao Function(int opcao) estadoDe;

  /// `null` depois de verificar.
  final ValueChanged<int>? onEscolher;

  static const _intervalo = 12.0;

  @override
  Widget build(BuildContext context) {
    final imagens = pergunta.imagensOpcoes;
    return Column(
      children: [
        for (var linha = 0; linha * 2 < imagens.length; linha++) ...[
          if (linha > 0) const SizedBox(height: _intervalo),
          Row(
            children: [
              for (var coluna = 0; coluna < 2; coluna++) ...[
                if (coluna > 0) const SizedBox(width: _intervalo),
                Expanded(child: _casa(linha * 2 + coluna)),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _casa(int i) {
    if (i >= pergunta.imagensOpcoes.length) return const SizedBox.shrink();
    final onEscolher = this.onEscolher;
    return _CasaBandeira(
      nome: pergunta.opcoes[i],
      bandeira: pergunta.imagensOpcoes[i],
      estado: estadoDe(i),
      onTap: onEscolher == null ? null : () => onEscolher(i),
    );
  }
}

class _CasaBandeira extends StatelessWidget {
  const _CasaBandeira({
    required this.nome,
    required this.bandeira,
    required this.estado,
    required this.onTap,
  });

  final String nome;
  final String bandeira;
  final EstadoOpcao estado;
  final VoidCallback? onTap;

  static const _altura = 122.0;

  @override
  Widget build(BuildContext context) {
    final borda = switch (estado) {
      EstadoOpcao.normal => context.cores.linha,
      EstadoOpcao.escolhida || EstadoOpcao.certa => context.cores.verde,
      EstadoOpcao.errada => Cor.laranja,
    };
    final marca = switch (estado) {
      EstadoOpcao.certa => (Icones.certo, context.cores.verde),
      EstadoOpcao.errada => (Icones.fechar, Cor.laranja),
      _ => null,
    };
    return Tocavel(
      onTap: onTap,
      escolhido: estado != EstadoOpcao.normal,
      rotulo: switch (estado) {
        EstadoOpcao.certa => '$nome, resposta certa',
        EstadoOpcao.errada => '$nome, resposta errada',
        _ => nome,
      },
      child: Container(
        height: _altura,
        decoration: BoxDecoration(
          color: estado == EstadoOpcao.normal
              ? context.cores.cartao
              : context.cores.superficie,
          borderRadius: BorderRadius.circular(Raio.cartao),
          border: Border(
            top: BorderSide(color: borda, width: 3),
            left: BorderSide(color: borda, width: 3),
            right: BorderSide(color: borda, width: 3),
            bottom: BorderSide(color: borda, width: 6),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Bandeira(
              bandeira,
              largura: 120,
              altura: 90,
              raio: 8,
              anel: Bandeira.contornoFino,
            ),
            if (marca != null)
              Positioned(
                top: 4,
                right: 10,
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.cores.cartao,
                    shape: BoxShape.circle,
                  ),
                  child: Icone(
                    marca.$1,
                    cor: marca.$2,
                    tamanho: 18,
                    espessura: 3,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
