import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// As três janelas de avião da capa da Volta ao mundo: a do meio inteira,
/// com o Bazaruto lá fora; as dos lados quase todas fora do ecrã, com Gizé
/// e Cahora Bassa. Desenhadas na app; as fotografias só se cortam.
///
/// As medidas são as do desenho, num ecrã de 393 de largura; num ecrã mais
/// baixo, as janelas encolhem juntas. Ao entrar, sobem 12 em 250 ms (sem
/// movimento, ficam logo no sítio). São decorativas: o leitor de ecrã não
/// as lê.
class JanelasAviao extends StatelessWidget {
  const JanelasAviao({super.key});

  static const _largura = 269.0;
  static const _altura = 398.0;

  /// De uma janela à seguinte (a do meio em x 62, as outras em −239 e 363).
  static const _passo = 301.0;

  /// À volta da moldura: 9 de verde-escuro e 1 de verde.
  static const _volta = 10.0;

  static const _subir = 12.0;
  static const _entrada = Duration(milliseconds: 250);

  static const _janelas = [
    (dx: -_passo, foto: 'lugares/v_gize.jpg', estore: 120.0),
    (dx: 0.0, foto: 'lugares/v_bazaruto.jpg', estore: 48.0),
    (dx: _passo, foto: 'lugares/v_cahora.jpg', estore: 48.0),
  ];

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, limites) {
          final k = (limites.maxHeight / (_altura + 2 * _volta + _subir)).clamp(
            0.0,
            1.0,
          );
          final meio = limites.maxWidth / 2;
          final janelas = Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              for (final j in _janelas)
                Positioned(
                  left: meio + (j.dx - _largura / 2 - _volta) * k,
                  top: (limites.maxHeight - (_altura + 2 * _volta) * k) / 2,
                  child: _Janela(foto: j.foto, estore: j.estore, k: k),
                ),
            ],
          );
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: _subir, end: 0),
            duration: context.semMovimento ? Duration.zero : _entrada,
            curve: Curves.easeOutCubic,
            builder: (context, dy, filho) =>
                Transform.translate(offset: Offset(0, dy), child: filho),
            child: janelas,
          );
        },
      ),
    );
  }
}

/// Uma janela: a volta verde, a moldura creme e, dentro, a fotografia com
/// o estore meio corrido por cima. [k] é a escala.
class _Janela extends StatelessWidget {
  const _Janela({required this.foto, required this.estore, required this.k});

  final String foto;

  /// A altura do estore por cima da fotografia.
  final double estore;
  final double k;

  static const _raio = 118.0;
  static const _moldura = 17.0;

  static const _linhaFora = Color(0xFF3A7857);
  static const _voltaEscura = Color(0xFF1F5238);
  static const _creme = [
    Color(0xFFE9DFCD),
    Color(0xFFFBF5E9),
    Color(0xFFF1E8D8),
  ];
  static const _estore = [Color(0xFFEFE6D5), Color(0xFFE2D7C2)];
  static const _pega = Color(0xFFC3B69D);

  @override
  Widget build(BuildContext context) {
    final raio = _raio * k;
    final dentro = (_raio - _moldura) * k;
    return Container(
      padding: EdgeInsets.all(k),
      decoration: BoxDecoration(
        color: _linhaFora,
        borderRadius: BorderRadius.circular(raio + 10 * k),
      ),
      child: Container(
        padding: EdgeInsets.all(9 * k),
        decoration: BoxDecoration(
          color: _voltaEscura,
          borderRadius: BorderRadius.circular(raio + 9 * k),
        ),
        child: Container(
          width: JanelasAviao._largura * k,
          height: JanelasAviao._altura * k,
          padding: EdgeInsets.all(_moldura * k),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(raio),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _creme,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(dentro),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Imagem(foto, ajuste: BoxFit.cover, reduzir: true),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: estore * k,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: _estore,
                      ),
                    ),
                    child: Align(
                      alignment: const Alignment(0, 0.7),
                      child: Container(
                        width: 46 * k,
                        height: 5 * k,
                        decoration: BoxDecoration(
                          color: _pega,
                          borderRadius: BorderRadius.circular(2.5 * k),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
