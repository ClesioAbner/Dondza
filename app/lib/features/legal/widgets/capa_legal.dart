import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../documento_legal.dart';

/// A capa de um texto legal (`2-politica-capa`): a seta, o título grande
/// em linhas equilibradas, «Em vigor desde…», «Lê-se em N minutos» e o
/// Dondo no canto. A folha do texto sobe [sobreposicao] por cima dela.
class CapaLegal extends StatelessWidget {
  const CapaLegal({
    super.key,
    required this.titulo,
    required this.documento,
    required this.onVoltar,
  });

  final String titulo;
  final DocumentoLegal documento;
  final VoidCallback onVoltar;

  /// O que a folha arredondada sobe por cima da capa.
  static const sobreposicao = 30.0;

  /// O espaço que o título deixa ao Dondo, à direita.
  static const _espacoDondo = 124.0;
  static const _ladoDondo = 236.0;

  @override
  Widget build(BuildContext context) {
    final cores = CoresLegal.de(context);
    final letra = cores.letra(documento.cor);
    final dondo = documento.dondo;
    final linhas = [
      if (documento.vigor.isNotEmpty)
        [const Pedaco('Em vigor desde '), ...documento.vigor],
      if (documento.leSeEm case final minutos?) [Pedaco(minutos)],
    ];
    return ColoredBox(
      color: cores.fundo(documento.cor),
      child: Stack(
        children: [
          if (dondo != null)
            Positioned(
              right: -24,
              bottom: sobreposicao - 64,
              width: _ladoDondo,
              height: _ladoDondo,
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
                  padding: EdgeInsets.only(
                    left: Margem.ecra,
                    right: Margem.ecra + (dondo == null ? 0 : _espacoDondo),
                  ),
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
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Margem.ecra,
                    ),
                    child: TextoMarcado(
                      [
                        for (final (i, linha) in linhas.indexed) ...[
                          if (i > 0) const Pedaco('\n'),
                          ...linha,
                        ],
                      ],
                      estilo: context.letra.corpo.copyWith(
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
