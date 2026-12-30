import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// As três cores do cabeçalho do resultado.
enum CorCabeca {
  /// Passou um passo: verde-escuro, letra branca.
  passou(Cor.verdeEscuro, CorExtra.branco, Color(0xCCFFFFFF)),

  /// Ainda não: menta, letra escura.
  aindaNao(Cor.mentaForte, Cor.texto, Color(0xFF3C4A40)),

  /// Um nível inteiro: laranja, letra escura.
  nivel(Cor.laranja, Cor.texto, Color(0xBF1F2A22));

  const CorCabeca(this.fundo, this.letra, this.subtitulo);

  final Color fundo;
  final Color letra;
  final Color subtitulo;
}

/// O cabeçalho do resultado, com os cantos de baixo redondos: o ×, o
/// subtítulo, o título grande, o Dondo à direita e, em baixo, as marcas ou
/// a frase do nível.
class CabecaResultado extends StatelessWidget {
  const CabecaResultado({
    super.key,
    required this.cor,
    required this.subtitulo,
    required this.titulo,
    required this.dondo,
    required this.onFechar,
    this.corpo,
    this.fundo,
    this.pose,
  });

  final CorCabeca cor;

  /// «Matemática, passo 3» ou só «Matemática».
  final String subtitulo;

  /// «Passaste!».
  final String titulo;

  /// Debaixo do título: «8 certas em 10».
  final String? corpo;

  /// Em baixo do cabeçalho: as marcas, ou a frase do nível.
  final Widget? fundo;
  final EstadoDondo dondo;

  /// Outra pose para o mesmo movimento (o Dondo a pensar no «Ainda não»).
  final PoseDondo? pose;

  /// O ×: volta ao caminho.
  final VoidCallback onFechar;

  static const _raio = 40.0;
  static const _ladoDondo = 170.0;

  /// O espaço do Dondo, à direita do texto.
  static const _textoAte = 140.0;

  @override
  Widget build(BuildContext context) {
    final corpo = this.corpo;
    final fundo = this.fundo;
    return Container(
      decoration: BoxDecoration(
        color: cor.fundo,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(_raio),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 4, Margem.ecra, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Transform.translate(
                  offset: const Offset(-14, 0),
                  child: BotaoIcone(
                    icone: Icones.fechar,
                    rotulo: 'Fechar',
                    cor: cor.letra,
                    onTap: onFechar,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // O Dondo fica por cima, à direita; o texto pára antes dele
              // (a imagem tem margem transparente).
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: _textoAte),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _ladoDondo),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subtitulo,
                            style: TextStyle(
                              fontFamily: Letra.familia,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              height: Letra.alturaNormal,
                              color: cor.subtitulo,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Semantics(
                            header: true,
                            liveRegion: true,
                            child: Text(
                              titulo,
                              style: TextStyle(
                                fontFamily: Letra.familia,
                                fontSize: 42,
                                fontWeight: FontWeight.w800,
                                height: 0.95,
                                letterSpacing: -2,
                                color: cor.letra,
                              ),
                            ),
                          ),
                          if (corpo != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              corpo,
                              style: TextStyle(
                                fontFamily: Letra.familia,
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                height: 1.15,
                                color: cor.letra,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: -10,
                    top: 0,
                    child: ExcludeSemantics(
                      child: DondoReaccao(
                        dondo,
                        pose: pose,
                        tamanho: _ladoDondo,
                      ),
                    ),
                  ),
                ],
              ),
              if (fundo != null) ...[const SizedBox(height: 56), fundo],
            ],
          ),
        ),
      ),
    );
  }
}
