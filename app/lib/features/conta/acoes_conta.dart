import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/perfil.dart';
import '../../core/account/repositorio_conta.dart';
import 'rascunho_conta.dart';

/// Os passos de entrar que vários ecrãs partilham (Login, Codigo,
/// APreparar).
extension AcoesConta on WidgetRef {
  RepositorioConta get _repositorio => read(repositorioContaProvider);

  /// Google ou Facebook (Login): com conta, entra e vai para o Início; sem
  /// ela, o nome vem da rede social e segue para o CriarPerfil.
  Future<void> entrarComRede(BuildContext context, RedeSocial rede) async {
    final perfil = await _repositorio.findBySocial(rede);
    if (!context.mounted) return;
    if (perfil != null) {
      entrar(context, perfil);
      return;
    }
    final social = await _repositorio.socialProfile(rede);
    read(rascunhoContaProvider.notifier).comRedeSocial(social);
    if (context.mounted) context.push(Rotas.criarPerfil).ignore();
  }

  /// Entra com uma conta que já existia.
  void entrar(BuildContext context, Perfil perfil) {
    read(contaProvider.notifier).signIn(perfil);
    read(rascunhoContaProvider.notifier).reset();
    context.go(Rotas.inicio);
  }

  /// Cria a conta com o que se escreveu no registo (APreparar).
  void criarConta() {
    read(contaProvider.notifier)
        .create(read(rascunhoContaProvider).toProfile());
    read(rascunhoContaProvider.notifier).reset();
  }
}
