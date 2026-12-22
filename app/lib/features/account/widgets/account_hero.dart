import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/assets.dart';
import '../../../core/dondo.dart';
import '../../../core/widgets/widgets.dart';

/// Topo do A03 e do A05: painel verde-claro de 322 dp (mais a barra de
/// estado) com o Dondo de 220, dois ícones dos temas, a seta e o nome.
class AccountHero extends StatelessWidget {
  const AccountHero({super.key, required this.pose, required this.onBack});

  final DondoPose pose;
  final VoidCallback onBack;

  static const height = 322.0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: top + height,
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                color: DzColors.surfaceContainerLow,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(36),
                ),
              ),
            ),
          ),
          Positioned.fill(
            top: top,
            child: Center(
              child: SizedBox(
                width: 390,
                child: Stack(
                  children: [
                    _themeIcon(
                      'cultura',
                      left: 34,
                      top: 88,
                      size: 52,
                      turn: -10,
                    ),
                    _themeIcon('trofeu', right: 36, top: 96, size: 50, turn: 8),
                    Positioned(
                      left: 85,
                      top: 76,
                      child: Dondo(pose, size: 220),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: DzIconButton(
                        icon: DzIcons.back,
                        semanticLabel: 'Voltar',
                        onPressed: onBack,
                      ),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      top: 12,
                      height: 44,
                      child: _Brand(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Ícone de um tema, rodado [turn] graus.
  Widget _themeIcon(
    String id, {
    double? left,
    double? right,
    required double top,
    required double size,
    required double turn,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      child: Transform.rotate(
        angle: turn * 3.141592653589793 / 180,
        child: ExcludeSemantics(
          child: Image.asset(DzImages.category(id), width: size, height: size),
        ),
      ),
    );
  }
}

/// Logótipo de 24 dp e «Dondza» 17/500.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 10,
      children: [
        const DondzaLogo(size: 24, barColor: DzColors.accent),
        Text(
          'Dondza',
          style: DzText.bodyLarge.copyWith(fontSize: 17, height: 1.2),
        ),
      ],
    );
  }
}
