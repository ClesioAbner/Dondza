import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../progresso/controlador_registo.dart';
import 'data/repositorio_salas.dart';
import 'domain/jogo_grupo.dart';

/// O jogo a quatro em curso (`null` fora de um jogo). Fica depois do fim,
/// para o Pódio o mostrar.
class ControladorJogoGrupo extends Notifier<PartidaGrupo?> {
  /// Uma resposta a caminho: outro toque (ou o tempo a acabar) não manda
  /// outra.
  bool _aResponder = false;

  RepositorioSalas get _repositorio => ref.read(repositorioSalasProvider);

  @override
  PartidaGrupo? build() => null;

  /// Pede as perguntas de [origem] e começa.
  Future<void> comecar(OrigemJogo origem) async {
    final novo = await _repositorio.perguntas(origem);
    state = PartidaGrupo(
      id: novo.id,
      origem: origem,
      jogadores: novo.jogadores,
      perguntas: novo.perguntas,
    );
  }

  void escolher(int opcao) {
    final partida = state;
    if (partida == null || _aResponder) return;
    state = partida.escolher(opcao);
  }

  /// «Verificar». Sem escolha, ou já respondida, nada.
  Future<void> verificar() async {
    final escolhida = state?.escolhida;
    if (escolhida != null) await _responder(escolhida);
  }

  /// O tempo acabou: conta como errada.
  Future<void> esgotar() => _responder(null);

  Future<void> _responder(int? escolhida) async {
    final partida = state;
    if (partida == null || partida.terminada || partida.respondida) return;
    if (_aResponder) return;
    _aResponder = true;
    try {
      final resposta = await _repositorio.responder(
        partida.id,
        partida.atual.id,
        escolhida,
      );
      // Saiu do jogo entretanto.
      if (state?.id != partida.id) return;
      state = partida.corrigir(resposta);
      unawaited(
        ref
            .read(registoProvider.notifier)
            .registar(
              certa: resposta.certa,
              disciplina: switch (partida.origem) {
                // As misturadas contam no dia, não no boletim de uma
                // disciplina.
                JogoDaSala(:final config) =>
                  config.misturadas ? null : config.disciplina,
                DueloBandeiras() => 'geo',
              },
            ),
      );
    } finally {
      _aResponder = false;
    }
  }

  /// «Continuar»: a pergunta seguinte ou, depois da última, o fim (o
  /// Pódio).
  void seguinte() {
    final partida = state;
    if (partida == null || !partida.respondida) return;
    state = partida.seguinte();
  }

  /// O × a meio: o jogo não conta.
  void sair() => state = null;
}

final controladorJogoGrupoProvider =
    NotifierProvider<ControladorJogoGrupo, PartidaGrupo?>(
      ControladorJogoGrupo.new,
    );
