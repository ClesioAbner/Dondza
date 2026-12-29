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
    final estilo = Letra.botao.copyWith(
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
          color: eu ? CorExtra.verdeClaro : null,
          borderRadius: BorderRadius.circular(Raio.campo),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$lugar',
                style: Letra.botao.copyWith(
                  fontSize: 15,
                  color: lugar <= 3 ? Cor.verdeEscuro : Cor.textoSecundario,
                ),
              ),
            ),
            if (foto) ...[
              _Foto(pessoa, tamanho: _foto),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(nome, style: estilo)),
            if (sobe) ...[
              const RotatedBox(
                quarterTurns: 3,
                child: Icone(
                  Icones.seguinte,
                  cor: Cor.verde,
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
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: CorExtra.porAbrir,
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
              style: Letra.botao.copyWith(fontSize: 15, color: Cor.verdeEscuro),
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
    const traco = Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: Cor.verde)),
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
              style: Letra.pequena.copyWith(
                color: Cor.verdeEscuro,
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
