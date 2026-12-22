import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../core/account/account_repository.dart';
import '../../core/dondo.dart';
import '../../core/widgets/widgets.dart';
import 'account_actions.dart';
import 'widgets/welcome_layout.dart';

/// A03 · Criar perfil: Google, Facebook ou o número (A04).
class CriarPerfilScreen extends ConsumerWidget {
  const CriarPerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return WelcomeLayout(
      pose: DondoPose.boa,
      title: 'Cria o teu perfil',
      subtitle:
          'Guarda os teus pontos e joga com amigos. É grátis e leva '
          '30 segundos.',
      extra: const _Perks(),
      onBack: () => context.popOrGo(AppRoutes.entrada),
      onGoogle: () => ref.socialSignUp(context, SocialProvider.google),
      onFacebook: () => ref.socialSignUp(context, SocialProvider.facebook),
      phoneLabel: 'Usar o número de telemóvel',
      onPhone: () => context.push(AppRoutes.criarConta),
      question: 'Já tens perfil?',
      link: 'Entrar',
      onLink: () => context.pushReplacement(AppRoutes.entrar),
    );
  }
}

/// O que se ganha com perfil: sequência, liga e amigos.
class _Perks extends StatelessWidget {
  const _Perks();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        DzPill(label: 'Sequência', icon: DzIcons.flame),
        DzPill(label: 'Liga', icon: DzIcons.award),
        DzPill(label: 'Amigos', icon: DzIcons.users),
      ],
    );
  }
}
