import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../relogio.dart';
import 'perfil.dart';
import 'repositorio_conta.dart';
import 'servico_autenticacao.dart';
import 'ultima_conta.dart';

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
  DateTime _agora() => ref.read(relogioProvider)();

  @override
  EstadoConta build() =>
      EstadoConta(perfil: ref.watch(repositorioContaProvider).ler());

  /// Criou a conta (Criar conta, ou o Nome). Por baixo do botão está «Ao
  /// criar a conta aceitas os Termos»: fica guardada a versão.
  void criar(Perfil perfil) => _mudar(perfil.aceitouTermos(_agora()));

  /// Entrou com uma conta que já existia (Google, Facebook, e-mail).
  void entrar(Perfil perfil) => _mudar(perfil.aceitouTermos(_agora()));

  /// Viu o aviso dos Termos novos no Início: não volta a aparecer.
  void aceitarTermos() => actualizar((p) => p.aceitouTermos(_agora()));

  /// Mudou o perfil, a meta ou o lembrete (EditarPerfil, Definições).
  void actualizar(Perfil Function(Perfil) mudanca) {
    if (state.perfil case final perfil?) _mudar(mudanca(perfil));
  }

  /// Terminou a sessão (Definições): o telemóvel lembra-se de quem era,
  /// para «Já tenho conta». Ao apagar a conta, [lembrar] é `false`.
  void sair({bool lembrar = true}) {
    final perfil = state.perfil;
    if (lembrar && perfil != null) {
      _repositorio.lembrar(UltimaConta.de(perfil)).ignore();
    }
    ref.read(servicoAutenticacaoProvider).sair().ignore();
    _mudar(null);
  }

  void _mudar(Perfil? perfil) {
    state = EstadoConta(perfil: perfil);
    _repositorio.guardar(perfil).ignore();
  }
}

final contaProvider = NotifierProvider<ControladorConta, EstadoConta>(
  ControladorConta.new,
);
