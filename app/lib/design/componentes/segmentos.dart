import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'esqueleto.dart';
import 'tocavel.dart';

/// Uma opção de [Segmentos].
class Segmento {
  const Segmento(
    this.texto, {
    this.icone,
    this.corIcone,
    this.espessuraIcone = 2,
    this.bloqueado = false,
    this.rotulo,
  });

  final String texto;

  /// Ícone de [Icones] antes do texto (o cadeado ou o ✓ dos níveis).
  final String? icone;
  final Color? corIcone;
  final double espessuraIcone;

  /// Não se pode escolher (nível por desbloquear).
  final bool bloqueado;

  /// O que o leitor de ecrã diz, se não for só o [texto].
  final String? rotulo;
}

/// As abas brancas com a escolhida a verde: os níveis do Caminho (T1–T3)
/// e os períodos do Progresso (Prog7, Prog30). [Segmentos.claro]: o fundo
/// menta com a escolhida branca («Como respondes», Nova sessão).
class Segmentos extends StatelessWidget {
  const Segmentos({
    super.key,
    required this.opcoes,
    required this.escolhida,
    required this.onEscolher,
    this.tamanhoLetra = 14,
  }) : claro = false;

  const Segmentos.claro({
    super.key,
    required this.opcoes,
    required this.escolhida,
    required this.onEscolher,
    this.tamanhoLetra = 17,
  }) : claro = true;

  final List<Segmento> opcoes;
  final int escolhida;
  final ValueChanged<int> onEscolher;

  /// 13 nos níveis, 14 nos períodos.
  final double tamanhoLetra;

  /// O fundo menta e a escolhida branca, com letra maior e mais alta.
  final bool claro;

  /// O `padding:4px` e o `gap:4px` do contentor.
  static const _espaco = 4.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(_espaco),
      decoration: BoxDecoration(
        color: claro ? context.cores.menta : context.cores.cartao,
        borderRadius: BorderRadius.circular(claro ? Raio.cartao : Raio.botao),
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
                claro: claro,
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
    required this.claro,
    required this.onTap,
  });

  final Segmento opcao;
  final bool escolhida;
  final double tamanhoLetra;
  final bool claro;
  final VoidCallback? onTap;

  /// A altura das abas claras (`.seg button` de 52).
  static const _alturaClara = 52.0;

  @override
  Widget build(BuildContext context) {
    final icone = opcao.icone;
    final corTexto = !escolhida
        ? context.cores.textoSecundario
        : claro
        ? context.cores.texto
        : CorExtra.branco;
    final fundo = !escolhida
        ? null
        : claro
        ? context.cores.escolha
        : context.cores.verdeCheio;
    return Tocavel(
      onTap: onTap,
      escolhido: escolhida,
      rotulo: opcao.rotulo ?? opcao.texto,
      child: Container(
        height: claro ? _alturaClara : Altura.toque,
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(
            claro ? Raio.botao : Raio.botaoCartao,
          ),
          boxShadow: claro && escolhida ? Sombra.suave : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Escolhido, o ícone vai na cor do texto (o visto do nível feito).
            if (icone != null) ...[
              Icone(
                icone,
                cor: escolhida
                    ? corTexto
                    : opcao.corIcone ?? context.cores.textoSecundario,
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
                style: context.letra.contador.copyWith(
                  fontSize: tamanhoLetra,
                  fontWeight: claro ? FontWeight.w800 : null,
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

/// Os [Segmentos] a carregar: o mesmo contentor, com a primeira aba
/// escolhida e o texto das outras em cinzento. [claro]: como os
/// [Segmentos.claro].
class EsqueletoSegmentos extends StatelessWidget {
  const EsqueletoSegmentos(this.quantos, {super.key, this.claro = false});

  final int quantos;
  final bool claro;

  @override
  Widget build(BuildContext context) {
    final altura = claro ? _Aba._alturaClara : Altura.toque;
    return Container(
      padding: const EdgeInsets.all(Segmentos._espaco),
      decoration: BoxDecoration(
        color: claro ? context.cores.menta : context.cores.cartao,
        borderRadius: BorderRadius.circular(claro ? Raio.cartao : Raio.botao),
      ),
      child: Row(
        children: [
          for (var i = 0; i < quantos; i++) ...[
            if (i > 0) const SizedBox(width: Segmentos._espaco),
            Expanded(
              child: i == 0
                  ? Esqueleto(
                      altura: altura,
                      raio: claro ? Raio.botao : Raio.botaoCartao,
                    )
                  : SizedBox(
                      height: altura,
                      child: const Center(
                        child: Esqueleto.linha(largura: 56, altura: 12),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
