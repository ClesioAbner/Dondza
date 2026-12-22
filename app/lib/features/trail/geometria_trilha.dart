import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../../core/dondo.dart';
import '../../core/nivel_trilha.dart';

/// Posições da trilha de cada nível, copiadas dos HTML (T02, T01, T03).
///
/// As coordenadas são as do HTML (tela de 390 de largura, com o topo
/// 8 dp acima do fim da barra de estado: ver [htmlTop]).
@immutable
class GeometriaTrilha {
  const GeometriaTrilha({
    required this.unitTop,
    required this.pathStart,
    required this.nodes,
    required this.pathEnd,
    required this.mascot,
    required this.mascotSize,
    required this.mascotAt,
    required this.footerTop,
    required this.pathColor,
  });

  /// Largura da tela dos HTML.
  static const width = 390.0;

  /// No HTML o conteúdo começa em y = 32; a barra de estado tem 40 dp.
  static const htmlTop = 8.0;

  /// T04: com perfil não há faixa do convidado e o cartão sobe.
  static const unitTopWithProfile = 124.0;

  /// T04: topo do aviso «Perfil criado…».
  static const profileSavedTop = 224.0;

  /// Topo do cartão da unidade.
  final double unitTop;

  /// O caminho sai do cartão da unidade…
  final Offset pathStart;

  /// …passa pelo centro de cada nó visível (anterior, atual, seguinte e
  /// troféu)…
  final List<Offset> nodes;

  /// …e continua até aqui.
  final Offset pathEnd;

  final PoseDondo mascot;
  final double mascotSize;

  /// Canto superior esquerdo do Dondo.
  final Offset mascotAt;

  /// Topo do cartão «A SEGUIR» (ou da faixa 2× XP no Difícil).
  final double footerTop;

  /// Cor dos pontos do caminho.
  final Color pathColor;

  /// Todos os pontos do caminho, por ordem.
  List<Offset> get pathPoints => [pathStart, ...nodes, pathEnd];

  static GeometriaTrilha of(NivelTrilha level) => switch (level) {
    NivelTrilha.iniciante => _iniciante,
    NivelTrilha.medio => _medio,
    NivelTrilha.dificil => _dificil,
  };

  // T02 · Iniciante: há a faixa do convidado, por isso tudo desce.
  static const _iniciante = GeometriaTrilha(
    unitTop: 176,
    pathStart: Offset(110, 262),
    nodes: [Offset(110, 322), Offset(250, 422), Offset(150, 524)],
    pathEnd: Offset(200, 600),
    mascot: PoseDondo.ola,
    mascotSize: 110,
    mascotAt: Offset(262, 484),
    footerTop: 612,
    pathColor: Cores.secondaryContainer,
  );

  // T01 · Médio.
  static const _medio = GeometriaTrilha(
    unitTop: 116,
    pathStart: Offset(110, 204),
    nodes: [
      Offset(110, 252),
      Offset(250, 358),
      Offset(150, 462),
      Offset(255, 556),
    ],
    pathEnd: Offset(200, 620),
    mascot: PoseDondo.boa,
    mascotSize: 108,
    mascotAt: Offset(10, 330),
    footerTop: 620,
    pathColor: Cores.outlineVariant,
  );

  // T03 · Difícil.
  static const _dificil = GeometriaTrilha(
    unitTop: 116,
    pathStart: Offset(110, 204),
    nodes: [
      Offset(110, 252),
      Offset(250, 356),
      Offset(150, 460),
      Offset(255, 560),
    ],
    pathEnd: Offset(200, 640),
    mascot: PoseDondo.festa,
    mascotSize: 104,
    mascotAt: Offset(8, 330),
    footerTop: 650,
    pathColor: Cores.accentContainerHigh,
  );
}
