import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/lembretes.dart';
import '../../core/conta/perfil.dart';
import '../../core/conta/regras_conta.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../core/relogio.dart';

/// A sessão que entrou no serviço mas ainda não tem conta na app, porque o
/// Google ou o Facebook não deram o nome: espera no «Como te chamas?».
class ControladorSessaoSemNome extends Notifier<Sessao?> {
  @override
  Sessao? build() => null;

  void guardar(Sessao? sessao) => state = sessao;
}

final sessaoSemNomeProvider =
    NotifierProvider<ControladorSessaoSemNome, Sessao?>(
      ControladorSessaoSemNome.new,
    );

/// Os passos de entrar que as páginas de conta partilham.
extension AcoesConta on WidgetRef {
  /// Depois de entrar no serviço: com conta, entra; sem ela, cria-a com o
  /// nome que veio (Google, Facebook, Criar conta) ou pede o nome.
  void seguirSessao(BuildContext context, Sessao sessao) {
    if (sessao.perfil case final perfil?) {
      read(contaProvider.notifier).entrar(
        perfil.copyWith(
          entrada: sessao.forma,
          emailPorConfirmar: sessao.emailPorConfirmar,
        ),
      );
      context.go(Rotas.inicio);
      return;
    }
    final nome = sessao.nome?.trim() ?? '';
    if (RegrasConta.nomeValido(nome)) {
      criarConta(context, sessao, nome);
    } else {
      read(sessaoSemNomeProvider.notifier).guardar(sessao);
      context.go(Rotas.nome);
    }
  }

  /// Cria a conta na app (`PUT /v1/eu`) com o [nome] e abre o Início.
  void criarConta(BuildContext context, Sessao sessao, String nome) {
    read(contaProvider.notifier).criar(
      Perfil(
        nome: nome.trim(),
        email: sessao.email,
        entrada: sessao.forma,
        metaDiaria: RegrasConta.perguntasPorDia,
        lembretes: const Lembretes(hora: RegrasConta.horaLembrete),
        criadaEm: read(relogioProvider)(),
        emailPorConfirmar: sessao.emailPorConfirmar,
      ),
    );
    read(sessaoSemNomeProvider.notifier).guardar(null);
    context.go(Rotas.inicio);
  }

  /// Vê no serviço se o e-mail já foi confirmado (ao voltar à app, depois
  /// do link). Se sim, o perfil deixa de o ter por confirmar. Sem rede,
  /// fica como estava e responde `false`.
  Future<bool> verSeConfirmou() async {
    final bool confirmou;
    try {
      confirmou = await read(servicoAutenticacaoProvider).emailConfirmado();
    } on Object {
      return false;
    }
    if (confirmou) {
      read(contaProvider.notifier)
          .actualizar((perfil) => perfil.copyWith(emailPorConfirmar: false));
    }
    return confirmou;
  }
}
