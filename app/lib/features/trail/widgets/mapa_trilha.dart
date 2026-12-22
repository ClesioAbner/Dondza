import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/dondo.dart';
import '../../../core/nivel_trilha.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/janela_trilha.dart';
import '../geometria_trilha.dart';
import 'caminho_trilha.dart';
import 'etiqueta_comecar.dart';

/// O mapa da trilha: o caminho tracejado, os nós, a etiqueta «COMEÇAR»
/// por cima do nó atual e o Dondo. Usa as coordenadas dos HTML.
class MapaTrilha extends StatelessWidget {
  const MapaTrilha({
    super.key,
    required this.level,
    required this.slots,
    required this.onStart,
  });

  final NivelTrilha level;

  /// Nós visíveis (ver `trailWindow`); `null` = posição vazia.
  final List<LugarTrilha?> slots;

  /// Toque no nó atual.
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final geometry = GeometriaTrilha.of(level);
    final current = slots.indexWhere((slot) => slot?.isCurrent ?? false);
    // Tudo sobe 8 dp: o conteúdo do HTML começa acima do fim da barra.
    Offset place(Offset html) => html.translate(0, -GeometriaTrilha.htmlTop);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CaminhoTrilha(
            points: [for (final p in geometry.pathPoints) place(p)],
            color: geometry.pathColor,
          ),
        ),
        for (var i = 0; i < slots.length && i < geometry.nodes.length; i++)
          if (slots[i] case final slot?)
            _NoEm(
              center: place(geometry.nodes[i]),
              child: NoTrilha(
                level: level,
                state: slot.state,
                isCurrent: slot.isCurrent,
                onTap: slot.isCurrent ? onStart : null,
                semanticLabel: _label(slot),
              ),
            ),
        if (current >= 0) _startLabel(place(geometry.nodes[current])),
        Positioned(
          left: geometry.mascotAt.dx,
          top: place(geometry.mascotAt).dy,
          child: Dondo(geometry.mascot, size: geometry.mascotSize),
        ),
      ],
    );
  }

  /// A etiqueta fica 50 dp acima do topo do nó atual, centrada nele.
  Widget _startLabel(Offset center) {
    final node = NoTrilha(level: level, state: EstadoNo.current);
    return Positioned(
      left: center.dx - 62,
      width: 124,
      top: center.dy - node.size / 2 - 50,
      child: Center(
        child: EtiquetaComecar(
          color: level == NivelTrilha.dificil ? Cores.accent : Cores.primary,
        ),
      ),
    );
  }

  /// O que o leitor de ecrã diz de cada nó (`aria-label` dos HTML).
  String _label(LugarTrilha slot) {
    final finalTest = slot.state == EstadoNo.trophy;
    if (finalTest) {
      final name = 'Teste final do nível ${level.label}';
      return slot.isCurrent ? '$name, começar' : '$name, bloqueado';
    }
    final lesson = 'Lição ${slot.step + 1}';
    return switch (slot.state) {
      EstadoNo.done => '$lesson, feita',
      EstadoNo.locked => '$lesson, bloqueada',
      _ => 'Lição atual, começar',
    };
  }
}

/// Um nó centrado em [center].
class _NoEm extends StatelessWidget {
  const _NoEm({required this.center, required this.child});

  final Offset center;
  final NoTrilha child;

  @override
  Widget build(BuildContext context) {
    final half = child.extent / 2;
    return Positioned(
      left: center.dx - half,
      top: center.dy - half,
      child: child,
    );
  }
}
