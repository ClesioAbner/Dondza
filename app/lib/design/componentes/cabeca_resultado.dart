import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'dondo_reaccao.dart';
import 'topo.dart';

/// As três cores do cabeçalho do resultado.
enum CorCabeca {
  /// Passou um passo: verde-escuro, letra branca (igual nos dois temas).
  passou,

  /// Ainda não: menta, letra escura (no escuro, menta escura e letra clara).
  aindaNao,

  /// Um nível inteiro: laranja, letra escura (igual nos dois temas).
  nivel;

  Color fundo(CoresDondza tema) => switch (this) {
    passou => Cor.verdeEscuro,
    aindaNao => tema.mentaForte,
    nivel => Cor.laranja,
  };

  Color letra(CoresDondza tema) => switch (this) {
    passou => CorExtra.branco,
    aindaNao => tema.texto,
    nivel => CoresDondza.claro.texto,
  };

  Color subtitulo(CoresDondza tema) => switch (this) {
    passou => const Color(0xCCFFFFFF),
    aindaNao =>
      tema.temaEscuro ? tema.textoSecundario : const Color(0xFF3C4A40),
    nivel => const Color(0xBF1F2A22),
  };
}

/// O cabeçalho de um resultado (Marra, batalha), com os cantos de baixo
/// redondos: o ×, o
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
    this.numero,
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

  /// O número enorme por cima do título (o «8» de «8 certas em 10» da
  /// sessão de estudo); sem subtítulo, o título fica mais pequeno.
  final String? numero;

  /// O ×: volta ao caminho (ou a Jogar).
  final VoidCallback onFechar;

  static const _raio = 40.0;
  static const _ladoDondo = 170.0;

  /// Com o [numero] gigante, o Dondo cresce com ele.
  static const _ladoDondoNumero = 210.0;

  /// O espaço do Dondo, à direita do texto.
  static const _textoAte = 140.0;

  @override
  Widget build(BuildContext context) {
    final corpo = this.corpo;
    final fundo = this.fundo;
    return Container(
      decoration: BoxDecoration(
        color: cor.fundo(context.cores),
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
                    cor: cor.letra(context.cores),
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
                      constraints: BoxConstraints(
                        minHeight: numero == null
                            ? _ladoDondo
                            : _ladoDondoNumero,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (numero case final numero?)
                            ExcludeSemantics(
                              child: Text(
                                numero,
                                style: TextStyle(
                                  fontFamily: Letra.familia,
                                  fontSize: 170,
                                  fontWeight: FontWeight.w800,
                                  height: 0.95,
                                  letterSpacing: -6,
                                  color: cor.letra(context.cores),
                                ),
                              ),
                            )
                          else
                            Text(
                              subtitulo,
                              style: TextStyle(
                                fontFamily: Letra.familia,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                height: Letra.alturaNormal,
                                color: cor.subtitulo(context.cores),
                              ),
                            ),
                          SizedBox(height: numero == null ? 8 : 0),
                          Semantics(
                            header: true,
                            liveRegion: true,
                            label: numero == null ? null : '$numero $titulo',
                            child: Text(
                              titulo,
                              style: TextStyle(
                                fontFamily: Letra.familia,
                                fontSize: numero == null ? 42 : 30,
                                fontWeight: FontWeight.w800,
                                height: 0.95,
                                letterSpacing: numero == null ? -2 : -1.2,
                                color: cor.letra(context.cores),
                              ),
                            ),
                          ),
                          if (corpo != null) ...[
                            SizedBox(height: numero == null ? 16 : 10),
                            Text(
                              corpo,
                              style: TextStyle(
                                fontFamily: Letra.familia,
                                fontSize: numero == null ? 21 : 16,
                                fontWeight: numero == null
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                height: 1.15,
                                color: cor.letra(context.cores),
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
                        tamanho: numero == null ? _ladoDondo : _ladoDondoNumero,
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
