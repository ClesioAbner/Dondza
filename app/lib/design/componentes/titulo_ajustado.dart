import 'package:flutter/widgets.dart';

/// Um título grande em até [linhas] linhas, sem partir palavras: se não
/// cabe, encolhe até [menor]; se nem assim cabe (letra grande, ecrã
/// estreito), ganha mais uma linha.
class TituloAjustado extends StatelessWidget {
  const TituloAjustado(
    this.texto, {
    super.key,
    required this.estilo,
    required this.menor,
    this.linhas = 1,
  });

  final String texto;

  /// O estilo no tamanho maior; tem de trazer o `fontSize`.
  final TextStyle estilo;

  /// O tamanho mais pequeno a que encolhe.
  final double menor;
  final int linhas;

  @override
  Widget build(BuildContext context) {
    final escala = MediaQuery.textScalerOf(context);
    final direccao = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, limites) {
        TextPainter medir(String texto, double tamanho, int? maxLinhas) =>
            TextPainter(
              text: TextSpan(
                text: texto,
                style: estilo.copyWith(fontSize: tamanho),
              ),
              textDirection: direccao,
              textScaler: escala,
              maxLines: maxLinhas,
            )..layout(maxWidth: limites.maxWidth);

        // Cabe nas linhas e nenhuma palavra fica partida a meio.
        bool cabe(double tamanho) {
          final tudo = medir(texto, tamanho, linhas);
          final passou = tudo.didExceedMaxLines;
          tudo.dispose();
          if (passou) return false;
          for (final palavra in texto.split(' ')) {
            final medida = medir(palavra, tamanho, null);
            final partida = medida.computeLineMetrics().length > 1;
            medida.dispose();
            if (partida) return false;
          }
          return true;
        }

        var tamanho = estilo.fontSize!;
        while (tamanho > menor && !cabe(tamanho)) {
          tamanho = (tamanho - 1).clamp(menor, tamanho);
        }
        return Semantics(
          header: true,
          child: Text(
            texto,
            style: estilo.copyWith(fontSize: tamanho),
            maxLines: linhas + 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
