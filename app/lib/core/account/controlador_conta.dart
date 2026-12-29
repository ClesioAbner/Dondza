import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'perfil.dart';
import 'repositorio_conta.dart';

/// A sessão: [profile] `null` = ainda não entrou (só vê a capa e o login).
@immutable
class EstadoConta {
  const EstadoConta({this.profile});

  final Perfil? profile;

  bool get signedIn => profile != null;
}

/// Entrar, criar conta, mudar o perfil e sair. Cada mudança é guardada.
class ControladorConta extends Notifier<EstadoConta> {
  RepositorioConta get _repository => ref.read(repositorioContaProvider);

  @override
  EstadoConta build() =>
      EstadoConta(profile: ref.watch(repositorioContaProvider).load());

  /// Criou a conta (Nome, no fim do registo).
  void create(Perfil profile) => _set(profile);

  /// Entrou com uma conta que já existia (Google, Facebook, Codigo).
  void signIn(Perfil profile) => _set(profile);

  /// Mudou o perfil, a meta ou o lembrete (EditarPerfil, Definições).
  void update(Perfil Function(Perfil) change) {
    if (state.profile case final profile?) _set(change(profile));
  }

  /// Terminou a sessão ou apagou a conta (Definições, ApagarConta).
  void signOut() => _set(null);

  void _set(Perfil? profile) {
    state = EstadoConta(profile: profile);
    _repository.save(profile).ignore();
  }
}

final contaProvider = NotifierProvider<ControladorConta, EstadoConta>(
  ControladorConta.new,
);
