import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Uma opção de [Segmentos].
class Segmento {
  const Segmento(
    this.texto, {
    this.icone,
    this.corIcone = Cor.textoSecundario,
    this.espessuraIcone = 2,
    this.bloqueado = false,
    this.rotulo,
  });

  final String texto;

  /// Ícone de [Icones] antes do texto (o cadeado ou o ✓ dos níveis).
  final String? icone;
  final Color corIcone;
  final double espessuraIcone;

  /// Não se pode escolher (nível por desbloquear).
  final bool bloqueado;

  /// O que o leitor de ecrã diz, se não for só o [texto].
  final String? rotulo;
}

/// As abas brancas com a escolhida a verde: os níveis do Caminho (T1–T3)
/// e os períodos do Progresso (Prog7, Prog30).
class Segmentos extends StatelessWidget {
  const Segmentos({
    super.key,
    required this.opcoes,
    required this.escolhida,
    required this.onEscolher,
    this.tamanhoLetra = 14,
  });

  final List<Segmento> opcoes;
  final int escolhida;
  final ValueChanged<int> onEscolher;

  /// 13 nos níveis, 14 nos períodos.
  final double tamanhoLetra;

  /// O `padding:4px` e o `gap:4px` do contentor.
  static const _espaco = 4.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_espaco),
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.botao),
      ),
      child: Row(
        children: [
          for (final (i, opcao) in opcoes.indexed) ...[
            if (i > 0) const SizedBox(width: _espaco),
            Expanded(
              child: _Aba(
                opcao: opcao,
                escolhida: i == escolhida,
                tamanhoLetra: tamanhoLetra,
                onTap: opcao.bloqueado ? null : () => onEscolher(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Aba extends StatelessWidget {
  const _Aba({
    required this.opcao,
    required this.escolhida,
    required this.tamanhoLetra,
    required this.onTap,
  });

  final Segmento opcao;
  final bool escolhida;
  final double tamanhoLetra;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final icone = opcao.icone;
    final corTexto = escolhida ? CorExtra.branco : Cor.textoSecundario;
    return Tocavel(
      onTap: onTap,
      escolhido: escolhida,
      rotulo: opcao.rotulo ?? opcao.texto,
      child: Container(
        height: Altura.toque,
        decoration: BoxDecoration(
          color: escolhida ? Cor.verde : null,
          borderRadius: BorderRadius.circular(Raio.botaoCartao),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icone != null && !escolhida) ...[
              Icone(
                icone,
                cor: opcao.corIcone,
                tamanho: 14,
                espessura: opcao.espessuraIcone,
              ),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                opcao.texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Letra.contador.copyWith(
                  fontSize: tamanhoLetra,
                  color: corTexto,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
