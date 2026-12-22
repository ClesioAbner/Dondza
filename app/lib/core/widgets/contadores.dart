import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import '../movimento.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Ícone de 22 dp + número 16/500 numa cor (base dos contadores).
class _IconeContagem extends StatelessWidget {
  const _IconeContagem({
    required this.icon,
    required this.color,
    required this.value,
    this.iconOverlay,
  });

  final Icones icon;
  final Color color;
  final Widget value;
  final Widget? iconOverlay;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tamanhos.touchMin,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icone(icon, size: 22, color: color),
              ?iconOverlay,
            ],
          ),
          DefaultTextStyle(
            style: Tipografia.bodyLarge.copyWith(height: 1.25, color: color),
            child: value,
          ),
        ],
      ),
    );
  }
}

/// Vidas: coração vermelho + número. Toca para abrir o X03.
///
/// Com [animateLoss], mostra a vida a perder-se: o coração sobe e desaparece
/// e o número rola de `count + 1` para `count` (B12).
class ContadorVidas extends StatelessWidget {
  const ContadorVidas({
    super.key,
    required this.count,
    this.onTap,
    this.animateLoss = false,
  });

  final int count;
  final VoidCallback? onTap;
  final bool animateLoss;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      semanticLabel: count == 1 ? '1 vida' : '$count vidas',
      child: _IconeContagem(
        icon: Icones.heart,
        color: Cores.error,
        iconOverlay: animateLoss
            ? const Icone(
                Icones.heart,
                size: 22,
                color: Cores.error,
              ).dzAnimate(context).dzHeartLost()
            : null,
        value: animateLoss ? _NumeroRolante(count + 1, count) : Text('$count'),
      ),
    );
  }
}

/// Número que rola para cima de [from] para [to] (`.roll`, 300 ms, atraso 400).
class _NumeroRolante extends StatelessWidget {
  const _NumeroRolante(this.from, this.to);

  final int from;
  final int to;

  static const _lineHeight = 20.0;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final n in [from, to])
          SizedBox(height: _lineHeight, child: Text('$n')),
      ],
    );
    // A janela (metade da coluna = 1 linha) fica parada; a coluna sobe.
    return ClipRect(
      child: Align(
        alignment: Alignment.topLeft,
        heightFactor: 0.5,
        child: column
            .dzAnimate(context)
            .custom(
              delay: const Duration(milliseconds: 400),
              duration: const Duration(milliseconds: 300),
              curve: Curvas.easeInOut,
              builder: (_, t, child) => Transform.translate(
                offset: Offset(0, -_lineHeight * t),
                child: child,
              ),
            ),
      ),
    );
  }
}

/// Sequência: chama laranja + dias. Toca para abrir o X01.
class ContadorSequencia extends StatelessWidget {
  const ContadorSequencia({super.key, required this.days, this.onTap});

  final int days;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      semanticLabel: days == 1
          ? 'Sequência de 1 dia'
          : 'Sequência de $days dias',
      child: _IconeContagem(
        icon: Icones.flame,
        color: Cores.accent,
        value: Text('$days'),
      ),
    );
  }
}

/// XP total: estrela verde + número.
class ContadorXp extends StatelessWidget {
  const ContadorXp({super.key, required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$xp XP',
      excludeSemantics: true,
      child: _IconeContagem(
        icon: Icones.star,
        color: Cores.primary,
        value: Text('$xp'),
      ),
    );
  }
}
