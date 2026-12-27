import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/relogio.dart';
import '../progresso/controlador_registo.dart';
import 'controlador_atividade.dart';
import 'data/repositorio_duelos.dart';
import 'domain/atividade.dart';
import 'domain/duelo.dart';

/// A batalha 1 contra 1 em jogo (`null` fora de uma batalha). Fica depois
/// do fim, para a VitoriaB a mostrar.
class ControladorDuelo extends Notifier<PartidaDuelo?> {
  /// Uma resposta a caminho: outro toque (ou o tempo a acabar) não manda
  /// outra.
  bool _aResponder = false;

  RepositorioDuelos get _repositorio => ref.read(repositorioDuelosProvider);

  @override
  PartidaDuelo? build() => null;

  /// Procurar encontrou [adversario]: pede as perguntas e começa.
  Future<void> comecar(String disciplina, Jogador adversario) async {
    final novo = await _repositorio.comecar(disciplina, adversario);
    state = PartidaDuelo(
      id: novo.id,
      disciplina: disciplina,
      adversario: adversario,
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
      // Saiu da batalha entretanto.
      if (state?.id != partida.id) return;
      state = partida.corrigir(resposta);
      unawaited(
        ref
            .read(registoProvider.notifier)
            .registar(certa: resposta.certa, disciplina: partida.disciplina),
      );
    } finally {
      _aResponder = false;
    }
  }

  /// «Continuar»: a pergunta seguinte ou, depois da última, o fim (que
  /// entra na lista «Hoje» da aba Jogar).
  void seguinte() {
    final partida = state;
    if (partida == null || !partida.respondida) return;
    final depois = partida.seguinte();
    state = depois;
    if (depois.terminada) {
      unawaited(
        ref
            .read(atividadeProvider.notifier)
            .registar(
              Atividade.batalha(
                tu: depois.pontosTu,
                adversario: depois.pontosAdversario,
                hora: ref.read(relogioProvider)(),
              ),
            ),
      );
      ref.invalidate(ultimasBatalhasProvider);
    }
  }

  /// O × a meio: a batalha não conta.
  void sair() => state = null;
}

final controladorDueloProvider =
    NotifierProvider<ControladorDuelo, PartidaDuelo?>(ControladorDuelo.new);
