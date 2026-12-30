import 'package:flutter/widgets.dart';

/// Um título que, quando não cabe numa linha, se parte em linhas do mesmo
/// tamanho («Termos / de uso», «Política de / privacidade»), como o
/// `text-wrap: balance` das páginas. Se uma palavra não cabe inteira,
/// encolhe até [menor].
class TituloEquilibrado extends StatelessWidget {
  const TituloEquilibrado(
    this.texto, {
    super.key,
    required this.estilo,
    double? menor,
    this.cabecalho = true,
  }) : menor = menor ?? 0;

  final String texto;

  /// O estilo no tamanho maior; tem de trazer o `fontSize`.
  final TextStyle estilo;

  /// O tamanho mais pequeno a que encolhe para uma palavra caber.
  final double menor;

  /// O leitor de ecrã diz que é um título.
  final bool cabecalho;

  @override
  Widget build(BuildContext context) {
    final escala = MediaQuery.textScalerOf(context);
    final direccao = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, limites) {
        final largura = limites.maxWidth;
        TextPainter medir(String texto, TextStyle estilo, double largura) =>
            TextPainter(
              text: TextSpan(text: texto, style: estilo),
              textDirection: direccao,
              textScaler: escala,
            )..layout(maxWidth: largura);
        int linhas(String texto, TextStyle estilo, double largura) {
          final medida = medir(texto, estilo, largura);
          final n = medida.computeLineMetrics().length;
          medida.dispose();
          return n;
        }

        /// A largura da palavra maior: abaixo dela, partia-se a meio.
        double palavraMaior(List<String> palavras, TextStyle estilo) {
          var maior = 0.0;
          for (final palavra in palavras) {
            final medida = medir(palavra, estilo, double.infinity);
            if (medida.width > maior) maior = medida.width;
            medida.dispose();
          }
          return maior;
        }

        // Encolhe até a palavra maior caber numa linha.
        var estilo = this.estilo;
        final palavras = texto.split(' ');
        while (estilo.fontSize! > menor &&
            palavras.any((p) => linhas(p, estilo, largura) > 1)) {
          estilo = estilo.copyWith(fontSize: estilo.fontSize! - 1);
        }

        // A largura mais pequena que dá as mesmas linhas, sem partir
        // palavras: assim ficam todas do mesmo tamanho.
        final total = linhas(texto, estilo, largura);
        var justa = largura;
        final minima = palavraMaior(palavras, estilo);
        if (total > 1 && minima < largura) {
          var menos = minima;
          var mais = largura;
          while (mais - menos > 1) {
            final meio = (menos + mais) / 2;
            if (linhas(texto, estilo, meio) == total) {
              mais = meio;
            } else {
              menos = meio;
            }
          }
          justa = mais;
        }
        final titulo = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: justa + 1),
          child: Text(texto, style: estilo),
        );
        return Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: cabecalho ? Semantics(header: true, child: titulo) : titulo,
        );
      },
    );
  }
}
