import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/account/account_controller.dart';
import '../../core/account/account_repository.dart';
import '../../core/account/profile.dart';
import 'sign_up_draft.dart';

/// As ações partilhadas pelos ecrãs de conta (A03, A05, H42).
extension AccountActions on WidgetRef {
  AccountRepository get _repository => read(accountRepositoryProvider);

  /// Entrar com Google / Facebook (A05): vai direto para a trilha.
  Future<void> socialSignIn(BuildContext context, SocialProvider via) async {
    final name = await _repository.socialName(via);
    read(accountProvider.notifier).signIn(Profile(name: name));
    if (context.mounted) context.go(AppRoutes.trilha);
  }

  /// Criar perfil com Google / Facebook (A03, H42): o nome vem da conta,
  /// falta só a meta (A09).
  Future<void> socialSignUp(BuildContext context, SocialProvider via) async {
    final name = await _repository.socialName(via);
    read(signUpDraftProvider.notifier).setNameAndPhone(name, null);
    if (context.mounted) context.push(AppRoutes.meta).ignore();
  }
}
