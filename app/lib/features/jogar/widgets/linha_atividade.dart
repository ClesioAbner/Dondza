import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/atividade.dart';
import '../domain/duelo.dart';

/// O ícone de uma linha: o traço, a sua cor e o fundo do quadrado.
typedef IconeLinha = ({String traco, Color cor, Color fundo});

/// Uma linha de actividade (Jogar: «Lição de Matemática»; Batalhas:
/// «Vitória»): o ícone num quadrado de 42, o título e o detalhe, e a hora
/// ou a seta à direita. Pelo menos 64 de altura.
class LinhaAtividade extends StatelessWidget {
  const LinhaAtividade({
    super.key,
    required this.icone,
    required this.titulo,
    this.detalhe,
    this.hora,
    this.onTap,
  });

  /// Uma linha da lista «Hoje», com a hora.
  LinhaAtividade.de(Atividade atividade, {super.key})
    : icone = iconeDe(atividade.tipo),
      titulo = atividade.titulo,
      detalhe = atividade.detalhe,
      hora = atividade.textoHora,
      onTap = null;

  final IconeLinha icone;
  final String titulo;
  final String? detalhe;

  /// «08:20», à direita; sem ela e com [onTap], a seta.
  final String? hora;
  final VoidCallback? onTap;

  /// Lições e treinos com o visto verde, vitórias com a ★ laranja, derrotas
  /// com o ×, salas com as pessoas (os ícones dos HTML).
  static IconeLinha iconeDe(TipoAtividade tipo) => switch (tipo) {
    TipoAtividade.licao ||
    TipoAtividade.treino ||
    TipoAtividade.ronda => _visto,
    TipoAtividade.vitoria => _estrela,
    TipoAtividade.derrota => _cruz,
    TipoAtividade.empate => _empate,
    TipoAtividade.sala => _sala,
  };

  /// O ícone de uma batalha passada (Batalhas).
  static IconeLinha iconeDoResultado(ResultadoDuelo resultado) =>
      switch (resultado) {
        ResultadoDuelo.vitoria => _estrela,
        ResultadoDuelo.derrota => _cruz,
        ResultadoDuelo.empate => _empate,
      };

  static const IconeLinha _visto = (
    traco: Icones.certo,
    cor: Cor.verde,
    fundo: Cor.superficie,
  );
  static const IconeLinha _estrela = (
    traco: Icones.estrela,
    cor: Cor.laranja,
    fundo: CorExtra.laranjaFundo,
  );
  static const IconeLinha _cruz = (
    traco: Icones.fechar,
    cor: Cor.textoSecundario,
    fundo: Cor.superficie,
  );
  static const IconeLinha _empate = (
    traco: Icones.estrela,
    cor: Cor.textoSecundario,
    fundo: Cor.superficie,
  );
  static const IconeLinha _sala = (
    traco: Icones.pessoas,
    cor: Cor.verde,
    fundo: Cor.superficie,
  );

  @override
  Widget build(BuildContext context) {
    final hora = this.hora;
    final linha = Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: Sombra.suave,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: icone.fundo,
              borderRadius: BorderRadius.circular(Raio.botaoCartao),
            ),
            child: Icone(icone.traco, cor: icone.cor, tamanho: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Letra.seccao),
                if (detalhe case final detalhe?) ...[
                  const SizedBox(height: 2),
                  Text(detalhe, style: Letra.apoio),
                ],
              ],
            ),
          ),
          if (hora != null) ...[
            const SizedBox(width: 12),
            Text(hora, style: Letra.apoio.copyWith(fontSize: 12)),
          ] else if (onTap != null) ...[
            const SizedBox(width: 12),
            const Icone(Icones.seguinte, cor: Cor.textoSecundario, tamanho: 20),
          ],
        ],
      ),
    );
    final rotulo = [titulo, ?detalhe, ?hora].join(', ');
    if (onTap == null) {
      return Semantics(
        container: true,
        label: rotulo,
        excludeSemantics: true,
        child: linha,
      );
    }
    return Tocavel(onTap: onTap, rotulo: rotulo, child: linha);
  }
}
