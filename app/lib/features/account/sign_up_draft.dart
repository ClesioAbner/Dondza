import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/account/daily_goal.dart';
import '../../core/account/profile.dart';

/// O que já se escreveu ao criar perfil ou entrar, entre ecrãs
/// (A04 → H37 → A09, A07 → A08). Não é guardado no telemóvel.
@immutable
class SignUpDraft {
  const SignUpDraft({this.name = '', this.phone, this.goal = DailyGoal.normal});

  final String name;

  /// Só os algarismos; `null` com Google / Facebook.
  final String? phone;
  final DailyGoal goal;

  Profile toProfile() => Profile(name: name.trim(), phone: phone, goal: goal);
}

class SignUpDraftController extends Notifier<SignUpDraft> {
  @override
  SignUpDraft build() => const SignUpDraft();

  void setNameAndPhone(String name, String? phone) =>
      state = SignUpDraft(name: name, phone: phone, goal: state.goal);

  void setGoal(DailyGoal goal) =>
      state = SignUpDraft(name: state.name, phone: state.phone, goal: goal);

  void reset() => state = const SignUpDraft();
}

final signUpDraftProvider =
    NotifierProvider<SignUpDraftController, SignUpDraft>(
      SignUpDraftController.new,
    );
