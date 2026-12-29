import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/forma_entrada.dart';
import '../../core/conta/perfil.dart';
import '../../core/conta/repositorio_conta.dart';
import 'rascunho_conta.dart';

/// Os passos de entrar que vários ecrãs partilham (Capa, Codigo, Nome).
extension AcoesConta on WidgetRef {
  RepositorioConta get _repositorio => read(repositorioContaProvider);

  /// Google ou Facebook (folha da Capa): com conta, entra e vai para o
  /// Início; sem ela, o nome vem da rede social e segue para o Nome, onde
  /// se confirma.
  Future<void> entrarComRede(BuildContext context, RedeSocial rede) async {
    final perfil = await _repositorio.procurarPorRede(rede);
    if (!context.mounted) return;
    if (perfil != null) {
      entrar(context, perfil, rede.forma);
      return;
    }
    final social = await _repositorio.perfilDaRede(rede);
    read(rascunhoContaProvider.notifier).comRedeSocial(social, rede.forma);
    if (context.mounted) context.push(Rotas.nome).ignore();
  }

  /// Entra com uma conta que já existia, pela [forma] escolhida agora.
  void entrar(BuildContext context, Perfil perfil, FormaEntrada forma) {
    read(contaProvider.notifier).entrar(perfil.copyWith(entrada: forma));
    read(rascunhoContaProvider.notifier).limpar();
    context.go(Rotas.inicio);
  }

  /// Cria a conta com o [nome] escrito no Nome e abre o Início.
  void criarConta(BuildContext context, String nome) {
    final rascunho = read(rascunhoContaProvider.notifier)..comNome(nome);
    read(contaProvider.notifier)
        .criar(read(rascunhoContaProvider).paraPerfil());
    rascunho.limpar();
    context.go(Rotas.inicio);
  }
}
