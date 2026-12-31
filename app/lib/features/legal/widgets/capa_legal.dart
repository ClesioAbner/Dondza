import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../documento_legal.dart';

/// A capa de um texto legal (`2-politica-capa`) e dos agradecimentos
/// (`7-agradecimentos`): a seta, o título grande em linhas equilibradas, as
/// [linhas] por baixo e o Dondo no canto. A folha do texto sobe
/// [sobreposicao] por cima dela.
class CapaLegal extends StatelessWidget {
  const CapaLegal({
    super.key,
    required this.titulo,
    required this.cor,
    required this.onVoltar,
    this.dondo,
    this.linhas = const [],
    this.linhasGrandes = false,
  });

  /// A capa de um texto: «Em vigor desde…» e «Lê-se em N minutos».
  factory CapaLegal.doTexto(
    DocumentoLegal documento, {
    Key? key,
    required String titulo,
    required VoidCallback onVoltar,
  }) {
    final linhas = [
      if (documento.vigor.isNotEmpty)
        [const Pedaco('Em vigor desde '), ...documento.vigor],
      if (documento.leSeEm case final minutos?) [Pedaco(minutos)],
    ];
    return CapaLegal(
      key: key,
      titulo: titulo,
      cor: documento.cor,
      dondo: documento.dondo,
      onVoltar: onVoltar,
      linhas: [
        for (final (i, linha) in linhas.indexed) ...[
          if (i > 0) const Pedaco('\n'),
          ...linha,
        ],
      ],
    );
  }

  final String titulo;
  final CorCapa cor;
  final VoidCallback onVoltar;

  /// O caminho do Dondo; sem ele (Créditos), o título usa a largura toda.
  final String? dondo;

  /// O que vai por baixo do título.
  final List<Pedaco> linhas;

  /// A frase dos agradecimentos: 19, branca, ao lado do Dondo (nos textos,
  /// 15 e um pouco apagada).
  final bool linhasGrandes;

  /// O que a folha arredondada sobe por cima da capa.
  static const sobreposicao = 30.0;

  /// O espaço que o título deixa ao Dondo, à direita.
  static const _espacoDondo = 124.0;
  static const _ladoDondo = 236.0;

  /// Nos agradecimentos: o Dondo mais pequeno, mais abaixo, e a frase
  /// mais estreita (três linhas, como no design).
  static const _ladoDondoPequeno = 196.0;
  static const _espacoFrase = 170.0;

  @override
  Widget build(BuildContext context) {
    final cores = CoresLegal.de(context);
    final letra = cores.letra(cor);
    final dondo = this.dondo;
    final aoLadoDoDondo = EdgeInsets.only(
      left: Margem.ecra,
      right: Margem.ecra + (dondo == null ? 0 : _espacoDondo),
    );
    return ColoredBox(
      color: cores.fundo(cor),
      child: Stack(
        children: [
          if (dondo != null)
            Positioned(
              right: linhasGrandes ? -30 : -24,
              bottom: sobreposicao - (linhasGrandes ? 44 : 64),
              width: linhasGrandes ? _ladoDondoPequeno : _ladoDondo,
              height: linhasGrandes ? _ladoDondoPequeno : _ladoDondo,
              child: ExcludeSemantics(
                child: Image.asset(dondo, fit: BoxFit.contain),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top,
              bottom: 36 + sobreposicao,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: Margem.ecra - Topo.recuo,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BotaoIcone(
                      icone: Icones.voltar,
                      rotulo: 'Voltar',
                      cor: letra,
                      onTap: onVoltar,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  // Nos agradecimentos o Dondo fica abaixo do título.
                  padding: linhasGrandes
                      ? const EdgeInsets.symmetric(horizontal: Margem.ecra)
                      : aoLadoDoDondo,
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: TituloEquilibrado(
                      titulo,
                      menor: 30,
                      estilo: context.letra.tituloAba.copyWith(
                        fontSize: 40,
                        height: 1.05,
                        letterSpacing: -1.6,
                        color: letra,
                      ),
                    ),
                  ),
                ),
                if (linhas.isNotEmpty) ...[
                  SizedBox(height: linhasGrandes ? 16 : 10),
                  Padding(
                    padding: linhasGrandes
                        ? const EdgeInsets.only(
                            left: Margem.ecra,
                            right: Margem.ecra + _espacoFrase,
                          )
                        : const EdgeInsets.symmetric(horizontal: Margem.ecra),
                    child: TextoMarcado(
                      linhas,
                      estilo: linhasGrandes
                          ? context.letra.corpo.copyWith(
                              fontSize: 19,
                              height: 23 / 19,
                              color: letra,
                            )
                          : context.letra.corpo.copyWith(
                              fontSize: 15,
                              height: 1.35,
                              color: letra.withValues(alpha: 0.86),
                            ),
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
