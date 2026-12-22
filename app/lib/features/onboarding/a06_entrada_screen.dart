import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/assets.dart';
import '../../core/widgets/widgets.dart';
import 'widgets/photo_backdrop.dart';

/// A06 · Entrada: foto de fundo, a promessa e os dois botões.
/// «Começar» leva à escolha do tema (J02), sem conta.
class EntradaScreen extends StatelessWidget {
  const EntradaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(
      DzSpacing.xl,
      MediaQuery.viewPaddingOf(context).bottom + DzSpacing.s,
    );

    return AnnotatedRegion(
      // Ícones da barra de estado em branco, por cima da foto.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: DzColors.photoBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const PhotoBackdrop(
              image: DzImages.splashPhoto,
              // `object-position: 50% 22%`
              alignment: Alignment(0, -0.56),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 16, 24, bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Brand(),
                    const Spacer(),
                    const _Promise(),
                    const SizedBox(height: DzSpacing.xxl),
                    DzButton(
                      label: 'Começar',
                      variant: DzButtonVariant.white,
                      onPressed: () => context.push(AppRoutes.categorias),
                    ),
                    const SizedBox(height: 10),
                    DzButton(
                      label: 'Já tenho conta',
                      variant: DzButtonVariant.ghost,
                      onPressed: () => showComingSoon(context),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logótipo de 26 dp com o nome «Dondza» 19/500 em branco.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        const DondzaLogo(size: 26, barColor: DzColors.accent),
        Text(
          'Dondza',
          style: DzText.title.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
            color: DzColors.onPrimary,
          ),
        ),
      ],
    );
  }
}

/// Título 32/600 e a nota «A primeira lição é sem conta.».
class _Promise extends StatelessWidget {
  const _Promise();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Aprende a jogar,\num pouco por dia.',
            style: DzText.display.copyWith(
              fontSize: 32,
              height: 1.1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.64,
              color: DzColors.onPrimary,
            ),
          ),
        ),
        Text(
          'A primeira lição é sem conta.',
          style: DzText.body.copyWith(
            fontSize: 15,
            height: 1.5,
            color: DzColors.onPrimary.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}
