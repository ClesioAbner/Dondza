import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Uma opção da [ListaEscolha].
class LinhaEscolha {
  const LinhaEscolha(
    this.titulo, {
    this.subtitulo,
    this.icone,
    this.direita,
    this.apagada = false,
  });

  final String titulo;

  /// A frase cinzenta por baixo («Dos passos que todos já passaram»).
  final String? subtitulo;

  /// A imagem à esquerda (a disciplina, o modo de jogo).
  final Widget? icone;

  /// O texto cinzento antes da marca («4 passos»).
  final String? direita;

  /// Ainda não se pode escolher (a cinzento).
  final bool apagada;
}

/// Como se marca a escolhida: o ponto branco (as frases do desafio, o
/// jogo da sala) ou o visto (as disciplinas do Sozinho).
enum MarcaEscolha { ponto, visto }

/// Uma lista branca em que se escolhe uma só opção: as frases do desafio,
/// as disciplinas do Sozinho e «O que vão jogar?». O mesmo bloco da
/// [ListaDondza] (cantos de 22, contorno fino), com a marca redonda à
/// direita. As linhas com imagem (modos, disciplinas) ficam todas a
/// negrito; nas frases, só a escolhida.
class ListaEscolha extends StatelessWidget {
  const ListaEscolha({
    super.key,
    required this.opcoes,
    required this.escolhida,
    required this.onEscolher,
    this.marca = MarcaEscolha.ponto,
    this.alturaLinha = 64,
    this.tamanhoLetra = 19,
    this.direitaForte = false,
  });

  final List<LinhaEscolha> opcoes;
  final int escolhida;
  final ValueChanged<int> onEscolher;
  final MarcaEscolha marca;
  final double alturaLinha;
  final double tamanhoLetra;

  /// O texto da direita a negrito, verde na escolhida (as horas do
  /// lembrete); senão, pequeno e cinzento.
  final bool direitaForte;

  static const _margem = 18.0;
  static const _icone = 34.0;
  static const _entreIconeTexto = 14.0;

  @override
  Widget build(BuildContext context) {
    final comIcone = opcoes.any((o) => o.icone != null);
    final inicioTexto = comIcone ? _margem + _icone + _entreIconeTexto : 0.0;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(Raio.lista),
          border: Border.all(color: context.cores.contornoBloco),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Raio.lista - 1),
          child: Column(
            children: [
              for (final (i, opcao) in opcoes.indexed) ...[
                if (i > 0)
                  Padding(
                    padding: EdgeInsets.only(left: inicioTexto),
                    child: SizedBox(
                      height: 1,
                      width: double.infinity,
                      child: ColoredBox(color: context.cores.separador),
                    ),
                  ),
                _Linha(
                  opcao: opcao,
                  escolhida: i == escolhida,
                  comIcone: comIcone,
                  altura: alturaLinha,
                  tamanhoLetra: tamanhoLetra,
                  marca: marca,
                  direitaForte: direitaForte,
                  onTap: opcao.apagada ? null : () => onEscolher(i),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({
    required this.opcao,
    required this.escolhida,
    required this.comIcone,
    required this.altura,
    required this.tamanhoLetra,
    required this.direitaForte,
    required this.marca,
    required this.onTap,
  });

  final LinhaEscolha opcao;
  final bool escolhida;
  final bool comIcone;
  final double altura;
  final double tamanhoLetra;
  final bool direitaForte;
  final MarcaEscolha marca;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitulo = opcao.subtitulo;
    final direita = opcao.direita;
    final cor = opcao.apagada
        ? context.cores.textoApagado
        : context.cores.texto;
    final textos = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          opcao.titulo,
          style: context.letra.corpo.copyWith(
            fontSize: tamanhoLetra,
            height: 1.25,
            fontWeight: escolhida || comIcone
                ? FontWeight.w800
                : FontWeight.w500,
            color: cor,
          ),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitulo,
            style: context.letra.apoio.copyWith(
              fontSize: 14,
              height: 1.3,
              color: context.cores.textoSecundario,
            ),
          ),
        ],
      ],
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: escolhida,
      child: Tocavel(
        onTap: onTap,
        rotulo: [opcao.titulo, ?subtitulo, ?direita].join(', '),
        escolhido: escolhida,
        child: Container(
          constraints: BoxConstraints(minHeight: altura),
          padding: const EdgeInsets.symmetric(
            horizontal: ListaEscolha._margem,
            vertical: 10,
          ),
          child: Row(
            children: [
              if (comIcone) ...[
                SizedBox.square(
                  dimension: ListaEscolha._icone,
                  child: Opacity(
                    opacity: opcao.apagada ? 0.45 : 1,
                    child: opcao.icone,
                  ),
                ),
                const SizedBox(width: ListaEscolha._entreIconeTexto),
              ],
              Expanded(child: textos),
              if (direita != null) ...[
                const SizedBox(width: 8),
                Text(
                  direita,
                  style: direitaForte
                      ? context.letra.tituloCartao.copyWith(
                          color: escolhida
                              ? context.cores.verde
                              : context.cores.texto,
                        )
                      : context.letra.apoio.copyWith(
                          fontSize: 14,
                          color: context.cores.textoSecundario,
                        ),
                ),
              ],
              const SizedBox(width: 14),
              _Marca(escolhida: escolhida, marca: marca),
            ],
          ),
        ),
      ),
    );
  }
}

/// A marca redonda de 24: cheia a verde (com o ponto ou o visto) ou só o
/// contorno. A escolhida também se vê pelo negrito, não só pela cor.
class _Marca extends StatelessWidget {
  const _Marca({required this.escolhida, required this.marca});

  final bool escolhida;
  final MarcaEscolha marca;

  static const _tamanho = 24.0;

  @override
  Widget build(BuildContext context) {
    if (!escolhida) {
      return Container(
        width: _tamanho,
        height: _tamanho,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: context.cores.contorno, width: 2),
        ),
      );
    }
    return Container(
      width: _tamanho,
      height: _tamanho,
      decoration: BoxDecoration(
        color: context.cores.verdeCheio,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: switch (marca) {
        MarcaEscolha.ponto => Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: context.cores.cartao,
            shape: BoxShape.circle,
          ),
        ),
        MarcaEscolha.visto => const Icone(
          Icones.certo,
          cor: CorExtra.branco,
          tamanho: 14,
          espessura: 3,
        ),
      },
    );
  }
}
