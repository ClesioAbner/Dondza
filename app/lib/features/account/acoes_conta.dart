import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/repositorio_conta.dart';
import 'rascunho_conta.dart';

/// As ações partilhadas pelos ecrãs de conta (A03, A05, H42).
extension AcoesConta on WidgetRef {
  RepositorioConta get _repository => read(repositorioContaProvider);

  /// Entrar com Google / Facebook (A05): vai direto para a trilha.
  Future<void> socialSignIn(BuildContext context, RedeSocial via) async {
    final profile = await _repository.findBySocial(via);
    if (!context.mounted) return;
    if (profile == null) {
      // Ainda não tem perfil com esta conta: cria-o.
      await socialSignUp(context, via);
      return;
    }
    read(contaProvider.notifier).signIn(profile);
    context.go(Rotas.trilha);
  }

  /// Criar perfil com Google / Facebook (A03, H42): o nome vem da conta,
  /// falta só a meta (A09).
  Future<void> socialSignUp(BuildContext context, RedeSocial via) async {
    final social = await _repository.socialProfile(via);
    read(rascunhoContaProvider.notifier)
      ..setNameAndPhone(social.name, null)
      ..setEmail(social.email);
    if (context.mounted) context.push(Rotas.meta).ignore();
  }
}
