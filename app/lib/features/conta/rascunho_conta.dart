import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/account/forma_entrada.dart';
import '../../core/account/perfil.dart';

/// O que já se sabe de uma conta nova, entre ecrãs (Email → Codigo → Nome,
/// ou Google/Facebook → Nome). Só vive em memória: a conta é criada no Nome.
///
/// A escola, a cidade e a classe não se pedem no registo: mudam-se depois
/// no Perfil.
@immutable
class RascunhoConta {
  const RascunhoConta({this.name = '', this.email, this.entrada});

  /// Da conta Google ou Facebook, se foi por aí; senão, vazio.
  final String name;

  /// O email confirmado pelo código, ou o da rede social.
  final String? email;

  /// Google, Facebook ou o código por email.
  final FormaEntrada? entrada;

  /// O plano de partida: 10 perguntas por dia, lembrete às 18:00.
  static const perguntasPorDia = 10;
  static const horaLembrete = 18;

  /// O nome mais comprido que se aceita (cabe no topo do Início com
  /// reticências).
  static const maxNome = 40;

  Perfil toProfile() => Perfil(
    name: name.trim(),
    email: email,
    entrada: entrada,
    dailyQuestions: perguntasPorDia,
    reminderHour: horaLembrete,
  );
}

class ControladorRascunho extends Notifier<RascunhoConta> {
  @override
  RascunhoConta build() => const RascunhoConta();

  /// Começa uma conta nova com o email confirmado pelo código (Codigo).
  void comEmail(String email) =>
      state = RascunhoConta(email: email, entrada: FormaEntrada.email);

  /// Começa uma conta nova com Google ou Facebook: o nome e o email vêm da
  /// conta.
  void comRedeSocial(Perfil social, FormaEntrada entrada) => state =
      RascunhoConta(name: social.name, email: social.email, entrada: entrada);

  /// O nome escrito no Nome.
  void comNome(String nome) => state = RascunhoConta(
    name: nome,
    email: state.email,
    entrada: state.entrada,
  );

  void reset() => state = const RascunhoConta();
}

final rascunhoContaProvider =
    NotifierProvider<ControladorRascunho, RascunhoConta>(
      ControladorRascunho.new,
    );
