import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/account/meta_diaria.dart';
import '../../core/account/perfil.dart';

/// O que já se escreveu ao criar perfil ou entrar, entre ecrãs
/// (A04 → H37 → A09, A07 → A08). Não é guardado no telemóvel.
@immutable
class RascunhoConta {
  const RascunhoConta({
    this.name = '',
    this.phone,
    this.goal = MetaDiaria.normal,
  });

  final String name;

  /// Só os algarismos; `null` com Google / Facebook.
  final String? phone;
  final MetaDiaria goal;

  Perfil toProfile() => Perfil(name: name.trim(), phone: phone, goal: goal);
}

class ControladorRascunho extends Notifier<RascunhoConta> {
  @override
  RascunhoConta build() => const RascunhoConta();

  void setNameAndPhone(String name, String? phone) =>
      state = RascunhoConta(name: name, phone: phone, goal: state.goal);

  void setGoal(MetaDiaria goal) =>
      state = RascunhoConta(name: state.name, phone: state.phone, goal: goal);

  void reset() => state = const RascunhoConta();
}

final rascunhoContaProvider =
    NotifierProvider<ControladorRascunho, RascunhoConta>(
      ControladorRascunho.new,
    );
