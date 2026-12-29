import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'perfil.dart';
import 'repositorio_conta.dart';

/// A sessão: [perfil] `null` = ainda não entrou (só vê a capa e o login).
@immutable
class EstadoConta {
  const EstadoConta({this.perfil});

  final Perfil? perfil;

  bool get entrou => perfil != null;
}

/// Entrar, criar conta, mudar o perfil e sair. Cada mudança é guardada.
class ControladorConta extends Notifier<EstadoConta> {
  RepositorioConta get _repositorio => ref.read(repositorioContaProvider);

  @override
  EstadoConta build() =>
      EstadoConta(perfil: ref.watch(repositorioContaProvider).ler());

  /// Criou a conta (Nome, no fim do registo).
  void criar(Perfil perfil) => _mudar(perfil);

  /// Entrou com uma conta que já existia (Google, Facebook, Codigo).
  void entrar(Perfil perfil) => _mudar(perfil);

  /// Mudou o perfil, a meta ou o lembrete (EditarPerfil, Definições).
  void actualizar(Perfil Function(Perfil) mudanca) {
    if (state.perfil case final perfil?) _mudar(mudanca(perfil));
  }

  /// Terminou a sessão ou apagou a conta (Definições, ApagarConta).
  void sair() => _mudar(null);

  void _mudar(Perfil? perfil) {
    state = EstadoConta(perfil: perfil);
    _repositorio.guardar(perfil).ignore();
  }
}

final contaProvider = NotifierProvider<ControladorConta, EstadoConta>(
  ControladorConta.new,
);
