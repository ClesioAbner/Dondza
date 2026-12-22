import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../core/account/account_repository.dart';
import '../../core/dondo.dart';
import 'account_actions.dart';
import 'widgets/welcome_layout.dart';

/// A05 · Entrar: Google, Facebook ou o número de telemóvel.
class EntrarScreen extends ConsumerWidget {
  const EntrarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return WelcomeLayout(
      pose: DondoPose.ola,
      title: 'Bem-vindo de volta',
      subtitle: 'Entra para continuar a tua sequência, os pontos e a liga.',
      onBack: () => context.popOrGo(AppRoutes.entrada),
      onGoogle: () => ref.socialSignIn(context, SocialProvider.google),
      onFacebook: () => ref.socialSignIn(context, SocialProvider.facebook),
      phoneLabel: 'Continuar com o número',
      onPhone: () => context.push(AppRoutes.entrarNumero),
      question: 'Ainda não tens perfil?',
      link: 'Criar perfil',
      onLink: () => context.pushReplacement(AppRoutes.criarPerfil),
    );
  }
}
