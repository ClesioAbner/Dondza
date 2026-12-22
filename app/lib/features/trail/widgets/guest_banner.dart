import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/widgets.dart';

/// Faixa laranja do T02: sem perfil, o progresso não fica guardado.
/// «Criar perfil» abre o A03.
class GuestBanner extends StatelessWidget {
  const GuestBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // 8 8 8 12 no HTML, menos a borda de 1 dp; o botão tem 44 dp de
      // alvo (36 visíveis), por isso o padding vertical é 4 dp menor.
      padding: const EdgeInsets.fromLTRB(11, 3, 7, 3),
      decoration: BoxDecoration(
        color: DzColors.accentContainer,
        borderRadius: BorderRadius.circular(DzRadius.l),
        border: Border.all(color: DzColors.accentContainerHigh),
      ),
      child: Row(
        spacing: 10,
        children: [
          const DzIcon(
            DzIcons.lock,
            size: 18,
            color: DzColors.onAccentContainer,
          ),
          Expanded(
            child: Text(
              'Sem perfil, o progresso não fica guardado.',
              style: DzText.bodySmall.copyWith(
                fontSize: 12,
                height: 1.35,
                color: DzColors.onAccentContainer,
              ),
            ),
          ),
          DzTappable(
            onTap: () => context.push(AppRoutes.criarPerfil),
            semanticLabel: 'Criar perfil',
            child: SizedBox(
              height: DzSizes.touchMin,
              child: Center(
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: DzColors.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Criar perfil',
                    style: DzText.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: DzColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
