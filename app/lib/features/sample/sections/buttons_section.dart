import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/widgets.dart';
import 'sample_section.dart';

/// Todas as variantes do [DzButton], em fundo claro e escuro.
class ButtonsSection extends StatelessWidget {
  const ButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    void tap() {}
    return SampleSection(
      title: 'BOTÕES',
      children: [
        DzButton(label: 'Verificar', onPressed: tap),
        DzButton(
          label: 'Continuar com Google',
          onPressed: tap,
          variant: DzButtonVariant.outlined,
          leading: const BrandIcon(BrandMark.google),
        ),
        DzButton(
          label: 'Continuar',
          onPressed: tap,
          variant: DzButtonVariant.danger,
        ),
        DzButton(
          label: 'Começar o nível Difícil',
          onPressed: tap,
          variant: DzButtonVariant.accent,
        ),
        const DzButton(label: 'Desativado', onPressed: null),
        Container(
          padding: const EdgeInsets.all(DzSpacing.l),
          decoration: BoxDecoration(
            color: DzColors.darkOverlay,
            borderRadius: BorderRadius.circular(DzRadius.xl),
          ),
          child: Column(
            spacing: 10,
            children: [
              DzButton(
                label: 'Começar',
                onPressed: tap,
                variant: DzButtonVariant.white,
              ),
              DzButton(
                label: 'Já tenho conta',
                onPressed: tap,
                variant: DzButtonVariant.ghost,
              ),
            ],
          ),
        ),
        DzLinkButton(label: 'Já tenho conta', onPressed: tap),
      ],
    );
  }
}
