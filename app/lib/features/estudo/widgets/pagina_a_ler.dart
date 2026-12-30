import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A primeira página dos apontamentos, num cartão branco, com uma linha
/// verde a descer por ela enquanto a IA lê (A criar). Sem movimento, a
/// linha fica parada a meio.
///
/// O texto é o do documento, tal como foi lido: uma primeira linha curta
/// e sem ponto final é o título.
class PaginaALer extends StatefulWidget {
  const PaginaALer({super.key, required this.texto});

  final String texto;

  /// Uma primeira linha até este tamanho, sem ponto final, é o título.
  static const tamanhoTitulo = 48;

  @override
  State<PaginaALer> createState() => _EstadoPaginaALer();
}

class _EstadoPaginaALer extends State<PaginaALer>
    with SingleTickerProviderStateMixin {
  late final _leitura = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  static const _largura = 277.0;
  static const _alturaMaxima = 393.0;
  static const _alturaMinima = 240.0;

  /// A faixa verde-clara que a linha deixa por baixo.
  static const _faixa = 64.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.semMovimento) {
      _leitura
        ..stop()
        ..value = 0.5;
    } else if (!_leitura.isAnimating) {
      _leitura.repeat();
    }
  }

  @override
  void dispose() {
    _leitura.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final altura = (MediaQuery.sizeOf(context).height * 0.44).clamp(
      _alturaMinima,
      _alturaMaxima,
    );
    final linhas = [
      for (final linha in widget.texto.split('\n'))
        if (linha.trim().isNotEmpty) linha.trim(),
    ];
    final primeira = linhas.firstOrNull;
    final temTitulo =
        primeira != null &&
        primeira.length <= PaginaALer.tamanhoTitulo &&
        !primeira.endsWith('.');
    final texto = context.letra.corpo.copyWith(
      fontSize: 15,
      height: 1.45,
      color: context.cores.texto,
    );

    return ExcludeSemantics(
      child: Container(
        width: _largura,
        height: altura,
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(Raio.cartao),
          border: Border.all(color: context.cores.linha),
          boxShadow: Sombra.flutuante,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Raio.cartao),
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, linha) in linhas.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: i == 0 && temTitulo
                            ? Text(
                                linha,
                                style: context.letra.titulo.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.8,
                                ),
                              )
                            : Text(linha, style: texto),
                      ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: AnimatedBuilder(
                  animation: _leitura,
                  builder: (_, linha) => Transform.translate(
                    offset: Offset(0, _leitura.value * (altura - 3)),
                    child: linha,
                  ),
                  child: Column(
                    children: [
                      Container(height: 3, color: Cor.verde),
                      Container(
                        height: _faixa,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Cor.verde.withValues(alpha: 0.14),
                              Cor.verde.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
