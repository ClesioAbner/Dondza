import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/account/objectivo.dart';
import '../../core/account/perfil.dart';

/// O que já se escreveu ao criar conta, entre ecrãs (Numero → Codigo →
/// CriarPerfil → Objectivo → Dados). Só vive em memória: o perfil é
/// guardado no fim (APreparar).
@immutable
class RascunhoConta {
  const RascunhoConta({
    this.name = '',
    this.phone,
    this.email,
    this.school = '',
    this.city = '',
    this.classe = Classes.omissao,
    this.objective = Objectivo.testes,
  });

  final String name;

  /// Só os algarismos; `null` com Google / Facebook.
  final String? phone;

  /// Da conta Google, se foi por aí.
  final String? email;

  /// Opcional.
  final String school;
  final String city;

  /// Ex.: «10ª».
  final String classe;
  final Objectivo objective;

  /// O plano de partida (Dados, Plano): 10 perguntas por dia, lembrete às
  /// 18:00.
  static const perguntasPorDia = 10;
  static const horaLembrete = 18;

  Perfil toProfile() {
    String? opcional(String texto) =>
        texto.trim().isEmpty ? null : texto.trim();
    return Perfil(
      name: name.trim(),
      phone: phone,
      email: email,
      grade: Classes.porExtenso(classe),
      province: opcional(city),
      school: opcional(school),
      city: opcional(city),
      objective: objective,
      dailyQuestions: perguntasPorDia,
      reminderHour: horaLembrete,
    );
  }

  RascunhoConta copyWith({
    String? name,
    String? school,
    String? city,
    String? classe,
    Objectivo? objective,
  }) {
    return RascunhoConta(
      name: name ?? this.name,
      phone: phone,
      email: email,
      school: school ?? this.school,
      city: city ?? this.city,
      classe: classe ?? this.classe,
      objective: objective ?? this.objective,
    );
  }
}

class ControladorRascunho extends Notifier<RascunhoConta> {
  @override
  RascunhoConta build() => const RascunhoConta();

  /// Começa uma conta nova com o número confirmado (Codigo).
  void comNumero(String phone) => state = RascunhoConta(phone: phone);

  /// Começa uma conta nova com Google ou Facebook (Login): o nome e o email
  /// vêm da conta.
  void comRedeSocial(Perfil social) =>
      state = RascunhoConta(name: social.name, email: social.email);

  void mudar(RascunhoConta Function(RascunhoConta) mudanca) =>
      state = mudanca(state);

  void reset() => state = const RascunhoConta();
}

final rascunhoContaProvider =
    NotifierProvider<ControladorRascunho, RascunhoConta>(
      ControladorRascunho.new,
    );
