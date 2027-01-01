/// Sessão e relógio fixos, para testes repetíveis.
library;

import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/conta/servico_autenticacao.dart';
import 'package:dondza/core/conta/ultima_conta.dart';
import 'package:dondza/core/relogio.dart';
import 'package:flutter_riverpod/misc.dart';

/// Domingo, 20 de dezembro de 2026, às 10h (a semana começa a 14).
final agoraTeste = DateTime(2026, 12, 20, 10);

/// Substitui o relógio por [agora]. Por omissão a pessoa já entrou (a Ana dos ecrãs);
/// `perfil: null` é quem ainda não entrou (só vê a capa e o login).
/// [conta] troca o repositório da conta (ex.: um que falha); [ultima] é
/// quem terminou a sessão neste telemóvel; [servico] troca o serviço de
/// entrar (o Firebase a fingir).
List<Override> sessao({
  DateTime? agora,
  Perfil? perfil = RepositorioContaFalso.exemplo,
  UltimaConta? ultima,
  RepositorioConta? conta,
  ServicoAutenticacao? servico,
}) {
  final tempo = agora ?? agoraTeste;
  return [
    relogioProvider.overrideWithValue(() => tempo),
    repositorioContaProvider.overrideWithValue(
      conta ?? RepositorioContaFalso.emMemoria(perfil, ultima),
    ),
    if (servico != null) servicoAutenticacaoProvider.overrideWithValue(servico),
  ];
}
