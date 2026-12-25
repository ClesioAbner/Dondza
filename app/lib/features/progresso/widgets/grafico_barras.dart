import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/registo_estudo.dart';

/// O cartão com as barras do Progresso: uma por dia (Prog7) ou por semana
/// (Prog30); a de hoje é laranja.
class GraficoBarras extends StatelessWidget {
  const GraficoBarras({super.key, required this.titulo, required this.barras});

  final String titulo;
  final List<Barra> barras;

  /// A barra mais alta; as outras à proporção.
  static const _alturaMaxima = 90.0;

  /// Cada coluna tem 130, com o rótulo por baixo.
  static const _alturaColuna = 130.0;

  @override
  Widget build(BuildContext context) {
    final maior = barras.fold(0, (m, b) => b.valor > m ? b.valor : m);
    return CartaoProgresso(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            // O `<b>` de 14 fica numa linha de letra 16, como a [Letra.legenda].
            child: Text(
              titulo,
              style: Letra.contador.copyWith(
                fontSize: 14,
                height: Letra.alturaNormal * 16 / 14,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: _alturaColuna,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final (i, barra) in barras.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _Coluna(
                      barra: barra,
                      altura: maior == 0
                          ? 0
                          : _alturaMaxima * barra.valor / maior,
                      atraso: Duration(milliseconds: 40 * i),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Coluna extends StatelessWidget {
  const _Coluna({
    required this.barra,
    required this.altura,
    required this.atraso,
  });

  final Barra barra;
  final double altura;
  final Duration atraso;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${barra.rotulo}: ${barra.valor} perguntas',
      container: true,
      excludeSemantics: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 24),
            height: altura,
            decoration: BoxDecoration(
              color: barra.atual ? Cor.laranja : CorExtra.barra,
              borderRadius: BorderRadius.circular(8),
            ),
          ).entrar(context, atraso: atraso),
          const SizedBox(height: 6),
          Text(barra.rotulo, style: Letra.apoio.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

/// O cartão branco do Progresso: cantos de 20 e a sombra suave.
class CartaoProgresso extends StatelessWidget {
  const CartaoProgresso({
    super.key,
    required this.padding,
    required this.child,
  });

  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: Sombra.suave,
      ),
      child: child,
    );
  }
}
