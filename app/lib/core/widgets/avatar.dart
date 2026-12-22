import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Foto redonda do perfil (E21: 72 dp, E28: 96 dp), ou as iniciais se não
/// houver foto, com um botão verde no canto (lápis ou câmara).
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.size,
    required this.initials,
    this.photo,
    this.badge,
    this.badgeSize = 28,
    this.badgeInset = -2,
    this.badgeLabel,
    this.onBadge,
    this.initialsSize,
  });

  final double size;

  /// Caminho do asset da foto; `null` mostra as [initials].
  final String? photo;
  final String initials;

  /// Ícone do botão do canto; `null` não mostra botão.
  final Icones? badge;
  final double badgeSize;

  /// Distância do botão à borda (negativa: sai um pouco do círculo).
  final double badgeInset;
  final String? badgeLabel;
  final VoidCallback? onBadge;

  /// Tamanho das iniciais; por omissão 14 nas listas e 36 % do círculo.
  final double? initialsSize;

  @override
  Widget build(BuildContext context) {
    final picture = ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: switch (photo) {
          // No HTML a foto é 4 % maior que o círculo, para não ver as bordas.
          final photo? => Transform.scale(
            scale: 1.04,
            child: Image.asset(photo, fit: BoxFit.cover),
          ),
          null => ColoredBox(
            color: Cores.secondaryContainer,
            child: Center(
              child: Text(
                initials,
                style: Tipografia.title.copyWith(
                  // 14/500 nas listas (R01), maior nas fotos grandes.
                  fontSize: initialsSize ?? (size <= 40 ? 14 : size * 0.36),
                  fontWeight: FontWeight.w500,
                  color: Cores.onSecondaryContainer,
                ),
              ),
            ),
          ),
        },
      ),
    );
    final badge = this.badge;
    if (badge == null) return ExcludeSemantics(child: picture);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ExcludeSemantics(child: picture),
          Positioned(
            right: badgeInset,
            bottom: badgeInset,
            child: Tocavel(
              onTap: onBadge,
              semanticLabel: badgeLabel,
              child: Container(
                width: badgeSize,
                height: badgeSize,
                decoration: const BoxDecoration(
                  color: Cores.primary,
                  shape: BoxShape.circle,
                  // Anel branco de 3 dp por fora (box-shadow 0 0 0 3px).
                  boxShadow: [BoxShadow(color: Cores.surface, spreadRadius: 3)],
                ),
                alignment: Alignment.center,
                child: Icone(
                  badge,
                  size: badgeSize / 2,
                  color: Cores.onPrimary,
                  strokeWidth: badgeSize < 30 ? 2.2 : 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
