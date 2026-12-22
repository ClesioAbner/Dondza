import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'perfil.dart';
import 'repositorio_conta.dart';

/// A sessão: [profile] `null` = ainda não entrou (só vê a capa e o login).
@immutable
class EstadoConta {
  const EstadoConta({this.profile, this.justCreated = false});

  final Perfil? profile;

  /// O perfil acabou de ser criado: o T04 mostra «Perfil criado…».
  final bool justCreated;

  bool get signedIn => profile != null;
}

/// Entrar, criar conta, mudar o perfil e sair. Cada mudança é guardada.
class ControladorConta extends Notifier<EstadoConta> {
  RepositorioConta get _repository => ref.read(repositorioContaProvider);

  @override
  EstadoConta build() =>
      EstadoConta(profile: ref.watch(repositorioContaProvider).load());

  /// Criou perfil (H38).
  void create(Perfil profile) => _set(profile, justCreated: true);

  /// Entrou com uma conta que já existia (A05 / A08).
  void signIn(Perfil profile) => _set(profile);

  /// Mudou o nome, a meta ou os avisos (E26, E28).
  void update(Perfil Function(Perfil) change) {
    if (state.profile case final profile?) _set(change(profile));
  }

  /// O T04 já mostrou «Perfil criado…» (começou uma lição).
  void dismissCreated() => state = EstadoConta(profile: state.profile);

  /// Saiu ou apagou a conta (E27 / H44).
  void signOut() => _set(null);

  void _set(Perfil? profile, {bool justCreated = false}) {
    state = EstadoConta(profile: profile, justCreated: justCreated);
    _repository.save(profile).ignore();
  }
}

final contaProvider = NotifierProvider<ControladorConta, EstadoConta>(
  ControladorConta.new,
);
