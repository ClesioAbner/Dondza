import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/account/meta_diaria.dart';
import '../../core/account/perfil.dart';

/// O que já se escreveu ao entrar ou criar conta, entre ecrãs
/// (A07 → A08 → A04 → A09). Não é guardado no telemóvel.
@immutable
class RascunhoConta {
  const RascunhoConta({
    this.name = '',
    this.phone,
    this.email,
    this.goal = MetaDiaria.normal,
  });

  final String name;

  /// Só os algarismos; `null` com Google / Facebook.
  final String? phone;

  /// Da conta Google, se foi por aí.
  final String? email;
  final MetaDiaria goal;

  Perfil toProfile() =>
      Perfil(name: name.trim(), phone: phone, email: email, goal: goal);

  RascunhoConta copyWith({
    String? name,
    String? phone,
    String? email,
    MetaDiaria? goal,
  }) {
    return RascunhoConta(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      goal: goal ?? this.goal,
    );
  }
}

class ControladorRascunho extends Notifier<RascunhoConta> {
  @override
  RascunhoConta build() => const RascunhoConta();

  /// O nome e o número substituem os anteriores (`null` apaga o número).
  void setNameAndPhone(String name, String? phone) => state = RascunhoConta(
    name: name,
    phone: phone,
    email: state.email,
    goal: state.goal,
  );

  /// O nome escolhido no A04 (o número fica o que já foi confirmado).
  void setName(String name) => state = state.copyWith(name: name);

  void setEmail(String? email) => state = RascunhoConta(
    name: state.name,
    phone: state.phone,
    email: email,
    goal: state.goal,
  );

  void setGoal(MetaDiaria goal) => state = state.copyWith(goal: goal);

  void reset() => state = const RascunhoConta();
}

final rascunhoContaProvider =
    NotifierProvider<ControladorRascunho, RascunhoConta>(
      ControladorRascunho.new,
    );
