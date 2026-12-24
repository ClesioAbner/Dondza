/// Sessão, progresso e relógio fixos, para testes repetíveis.
library;

import 'package:dondza/core/account/perfil.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/progress/progresso_convidado.dart';
import 'package:dondza/core/progress/repositorio_progresso.dart';
import 'package:dondza/core/relogio.dart';
import 'package:dondza/features/lesson/data/repositorio_licoes.dart';
import 'package:flutter_riverpod/misc.dart';

/// Domingo, 20 de dezembro de 2026, às 10h (a semana começa a 14).
final testNow = DateTime(2026, 12, 20, 10);

/// Substitui o progresso guardado por [progress] (em memória) e o relógio
/// por [now]. Por omissão a pessoa já entrou (a Ana dos ecrãs);
/// `profile: null` é quem ainda não entrou (só vê a capa e o login).
/// [conta] troca o repositório da conta (ex.: um que falha).
///
/// As lições vêm de [lessons]: por omissão, a lição de exemplo dos ecrãs
/// do design, para as capturas não mudarem com o banco de perguntas.
List<Override> sessao({
  ProgressoConvidado progress = const ProgressoConvidado(),
  DateTime? now,
  Perfil? profile = RepositorioContaFalso.sample,
  RepositorioLicoes lessons = const RepositorioLicoesDemo(),
  RepositorioConta? conta,
}) {
  final time = now ?? testNow;
  return [
    repositorioProgressoProvider.overrideWithValue(
      RepositorioProgressoMemoria(progress),
    ),
    relogioProvider.overrideWithValue(() => time),
    repositorioContaProvider.overrideWithValue(
      conta ?? RepositorioContaFalso.inMemory(profile),
    ),
    repositorioLicoesProvider.overrideWithValue(lessons),
  ];
}
