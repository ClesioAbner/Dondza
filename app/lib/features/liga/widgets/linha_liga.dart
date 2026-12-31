import 'package:flutter/widgets.dart';

import '../../../core/numeros.dart';
import '../../../design/design.dart';
import '../domain/classificacao.dart';

/// Uma linha da Liga: o lugar, a foto (ou a inicial), o nome, a seta de
/// quem sobe e o XP da semana. A própria pessoa fica a verde-claro e com
/// «(tu)» no nome: não só pela cor.
class LinhaLiga extends StatelessWidget {
  const LinhaLiga({
    super.key,
    required this.lugar,
    required this.pessoa,
    required this.nome,
    required this.sobe,
    this.foto = true,
  });

  /// 1, 2, 3…
  final int lugar;
  final Lugar pessoa;

  /// O nome mostrado: «Ana (tu)», «10.ª B (a tua turma)».
  final String nome;

  /// Está entre os que sobem de liga.
  final bool sobe;

  /// Na escola as linhas são turmas: sem foto.
  final bool foto;

  static const _altura = 56.0;
  static const _foto = 36.0;

  @override
  Widget build(BuildContext context) {
    final xp = Numeros.milhares(pessoa.pontos);
    final eu = pessoa.souEu;
    final estilo = context.letra.botao.copyWith(
      fontSize: 15,
      fontWeight: eu ? FontWeight.w800 : FontWeight.w600,
    );
    return Semantics(
      label: '$lugar.º lugar, $nome, $xp XP${sobe ? ', a subir' : ''}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: _altura),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: eu ? context.cores.realce : null,
          borderRadius: BorderRadius.circular(Raio.campo),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$lugar',
                style: context.letra.botao.copyWith(
                  fontSize: 15,
                  color: lugar <= 3
                      ? context.cores.verdeEscuro
                      : context.cores.textoSecundario,
                ),
              ),
            ),
            if (foto) ...[
              _Foto(pessoa, tamanho: _foto),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(nome, style: estilo)),
            if (sobe) ...[
              RotatedBox(
                quarterTurns: 3,
                child: Icone(
                  Icones.seguinte,
                  cor: context.cores.verde,
                  tamanho: 16,
                  espessura: 2.6,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text('$xp XP', style: estilo),
          ],
        ),
      ),
    );
  }
}

/// A foto redonda de exemplo ou, sem ela, a inicial.
class _Foto extends StatelessWidget {
  const _Foto(this.pessoa, {required this.tamanho});

  final Lugar pessoa;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final foto = pessoa.foto;
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.cores.apagado,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: foto != null
          ? Imagem(
              '$foto.jpg',
              largura: tamanho,
              altura: tamanho,
              ajuste: BoxFit.cover,
              reduzir: true,
            )
          : Text(
              pessoa.nome.characters.first.toUpperCase(),
              style: context.letra.botao.copyWith(
                fontSize: 15,
                color: context.cores.verdeEscuro,
              ),
            ),
    );
  }
}

/// «Sobem para Diamante»: a linha entre quem sobe e os outros.
class LinhaSobem extends StatelessWidget {
  const LinhaSobem({super.key, required this.liga});

  final String liga;

  @override
  Widget build(BuildContext context) {
    final traco = Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: context.cores.verde)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          traco,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              'Sobem para $liga',
              style: context.letra.pequena.copyWith(
                color: context.cores.verdeEscuro,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          traco,
        ],
      ),
    );
  }
}

/// Uma [LinhaLiga] a carregar: o lugar, a foto (com [foto]), o nome e o XP
/// em cinzento, com a mesma altura.
class EsqueletoLinhaLiga extends StatelessWidget {
  const EsqueletoLinhaLiga({super.key, required this.indice, this.foto = true});

  /// Para variar a largura do nome de linha para linha.
  final int indice;
  final bool foto;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: LinhaLiga._altura),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const SizedBox(
            width: 26,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Esqueleto.linha(largura: 10, altura: 14),
            ),
          ),
          if (foto) ...[
            const Esqueleto.circulo(LinhaLiga._foto),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Esqueleto.linha(
                largura: Esqueleto.larguraDe(indice) * 0.6,
                altura: 14,
              ),
            ),
          ),
          const Esqueleto.linha(largura: 64, altura: 14),
        ],
      ),
    );
  }
}
