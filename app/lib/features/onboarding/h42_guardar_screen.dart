import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/account/account_repository.dart';
import '../../core/dondo.dart';
import '../../core/progress/progress_controller.dart';
import '../../core/widgets/widgets.dart';
import '../account/account_actions.dart';

/// H42 · Perfil: folha que sobe depois da primeira lição e pede para
/// criar um perfil (Google, Facebook, número) ou entrar.
class GuardarPerfilScreen extends ConsumerWidget {
  const GuardarPerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xp = ref.watch(progressProvider.select((p) => p.xp));

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: 'Criar perfil',
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          10,
          24,
          24 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Handle(),
            const SizedBox(height: 14),
            _Intro(xp: xp),
            const SizedBox(height: DzSpacing.l),
            DzButton(
              label: 'Continuar com Google',
              variant: DzButtonVariant.outlined,
              leading: const BrandIcon(BrandMark.google),
              onPressed: () => ref.socialSignUp(context, SocialProvider.google),
            ),
            const SizedBox(height: 10),
            DzButton(
              label: 'Continuar com Facebook',
              variant: DzButtonVariant.outlined,
              leading: const BrandIcon(BrandMark.facebook),
              onPressed: () =>
                  ref.socialSignUp(context, SocialProvider.facebook),
            ),
            const SizedBox(height: 10),
            DzButton(
              label: 'Usar o número de telemóvel',
              onPressed: () => context.push(AppRoutes.criarConta),
            ),
            const SizedBox(height: DzSpacing.xs),
            DzLinkButton(
              label: 'Já tenho conta',
              onPressed: () => context.push(AppRoutes.entrar),
            ),
            DzLinkButton(
              label: 'Agora não, continuar sem guardar',
              style: DzText.bodySmall.copyWith(
                color: DzColors.onSurfaceVariant,
              ),
              onPressed: () => context.go(AppRoutes.trilha),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pega de 32 × 4 dp no topo da folha.
class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 32,
        height: 4,
        decoration: BoxDecoration(
          color: DzColors.outline,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// O Dondo de 84 dp, o título e o aviso de que o progresso se perde.
class _Intro extends StatelessWidget {
  const _Intro({required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    final note = DzText.body.copyWith(
      fontSize: 14,
      height: 1.45,
      color: DzColors.onSurfaceVariant,
    );
    return Row(
      spacing: 12,
      children: [
        const Dondo(DondoPose.boa, size: 84),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Cria o teu perfil',
                  style: DzText.title.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Text.rich(
                TextSpan(
                  style: note,
                  children: [
                    const TextSpan(text: 'Sem perfil, os '),
                    TextSpan(
                      text: '$xp XP',
                      style: const TextStyle(
                        color: DzColors.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const TextSpan(text: ' e a sequência perdem-se. É grátis.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
