import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/perfil.dart';
import '../../core/account/repositorio_conta.dart';
import 'rascunho_conta.dart';

/// As ações partilhadas pelos ecrãs de conta (A03, A05, H42).
extension AcoesConta on WidgetRef {
  RepositorioConta get _repository => read(repositorioContaProvider);

  /// Entrar com Google / Facebook (A05): vai direto para a trilha.
  Future<void> socialSignIn(BuildContext context, RedeSocial via) async {
    final name = await _repository.socialName(via);
    read(contaProvider.notifier).signIn(Perfil(name: name));
    if (context.mounted) context.go(Rotas.trilha);
  }

  /// Criar perfil com Google / Facebook (A03, H42): o nome vem da conta,
  /// falta só a meta (A09).
  Future<void> socialSignUp(BuildContext context, RedeSocial via) async {
    final name = await _repository.socialName(via);
    read(rascunhoContaProvider.notifier).setNameAndPhone(name, null);
    if (context.mounted) context.push(Rotas.meta).ignore();
  }
}
