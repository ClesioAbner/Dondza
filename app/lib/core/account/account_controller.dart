import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account_repository.dart';
import 'profile.dart';

/// Quem está a usar a app: convidado ([profile] `null`) ou com perfil.
@immutable
class AccountState {
  const AccountState({this.profile, this.justCreated = false});

  final Profile? profile;

  /// O perfil acabou de ser criado: o T04 mostra «Perfil criado…».
  final bool justCreated;

  bool get isGuest => profile == null;
}

/// Entrar, criar perfil, mudar o perfil e sair. Cada mudança é guardada.
class AccountController extends Notifier<AccountState> {
  AccountRepository get _repository => ref.read(accountRepositoryProvider);

  @override
  AccountState build() =>
      AccountState(profile: ref.watch(accountRepositoryProvider).load());

  /// Criou perfil (H38).
  void create(Profile profile) => _set(profile, justCreated: true);

  /// Entrou com uma conta que já existia (A05 / A08).
  void signIn(Profile profile) => _set(profile);

  /// Mudou o nome, a meta ou os avisos (E26, E28).
  void update(Profile Function(Profile) change) {
    if (state.profile case final profile?) _set(change(profile));
  }

  /// O T04 já mostrou «Perfil criado…» (começou uma lição).
  void dismissCreated() => state = AccountState(profile: state.profile);

  /// Saiu ou apagou a conta (E27 / H44).
  void signOut() => _set(null);

  void _set(Profile? profile, {bool justCreated = false}) {
    state = AccountState(profile: profile, justCreated: justCreated);
    _repository.save(profile).ignore();
  }
}

final accountProvider = NotifierProvider<AccountController, AccountState>(
  AccountController.new,
);
