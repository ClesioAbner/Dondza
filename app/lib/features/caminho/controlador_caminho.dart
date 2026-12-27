import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/nivel_trilha.dart';
import '../../core/relogio.dart';
import '../jogar/controlador_atividade.dart';
import '../jogar/domain/atividade.dart';
import 'data/repositorio_caminho.dart';
import 'domain/caminho.dart';

/// O progresso do Caminho de todas as disciplinas.
class ControladorCaminhos extends Notifier<Map<String, ProgressoCaminho>> {
  @override
  Map<String, ProgressoCaminho> build() =>
      ref.watch(repositorioCaminhoProvider).ler();

  /// Conta uma lição acabada, guarda e deixa o fim pronto para o
  /// Resultado ([fimLicaoProvider]).
  Future<FimLicao> concluir({
    required String disciplina,
    required String nomeDisciplina,
    required NivelTrilha nivel,
    required ResultadoLicao resultado,
  }) async {
    final antes = state[disciplina] ?? const ProgressoCaminho();
    final depois = antes.concluir(nivel, resultado);
    final fim = FimLicao(
      disciplina: disciplina,
      nomeDisciplina: nomeDisciplina,
      nivel: nivel,
      resultado: resultado,
      avancou: !identical(antes, depois),
      resumo: depois.resumo(nivel),
    );
    if (fim.avancou) {
      state = {...state, disciplina: depois};
      try {
        await ref.read(repositorioCaminhoProvider).guardar(state);
      } on Object catch (erro) {
        // Não guardar no telemóvel não pode prender o aluno no fim da lição:
        // o passo conta nesta sessão.
        debugPrint('Caminho por guardar: $erro');
      }
    }
    // Também uma revisão entra na lista «Hoje» da aba Jogar.
    unawaited(
      ref
          .read(atividadeProvider.notifier)
          .registar(
            Atividade.licao(
              disciplina: nomeDisciplina,
              exame: resultado.exame,
              certas: resultado.certas,
              total: resultado.total,
              xp: resultado.xp,
              hora: ref.read(relogioProvider)(),
            ),
          ),
    );
    ref.read(fimLicaoProvider.notifier).mostrar(fim);
    return fim;
  }
}

final caminhosProvider =
    NotifierProvider<ControladorCaminhos, Map<String, ProgressoCaminho>>(
      ControladorCaminhos.new,
    );

/// O Caminho de uma disciplina (do início, se ainda não jogou).
final caminhoProvider = Provider.family<ProgressoCaminho, String>(
  (ref, disciplina) =>
      ref.watch(caminhosProvider)[disciplina] ?? const ProgressoCaminho(),
);

/// A última lição acabada, que o Resultado e o Subiu mostram.
class ControladorFimLicao extends Notifier<FimLicao?> {
  @override
  FimLicao? build() => null;

  void mostrar(FimLicao fim) => state = fim;
}

final fimLicaoProvider = NotifierProvider<ControladorFimLicao, FimLicao?>(
  ControladorFimLicao.new,
);
