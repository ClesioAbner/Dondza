import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../disciplinas/domain/fonte_ronda.dart';
import '../progresso/controlador_registo.dart';
import 'data/repositorio_duelos.dart';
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

  /// Encontrámos: pede as perguntas e começa. Devolve `false` se o
  /// adversário saiu antes do início.
  Future<bool> comecar(Encontro encontro) async {
    final novo = await _repositorio.comecar(encontro);
    if (novo == null) return false;
    state = PartidaDuelo(
      id: novo.id,
      disciplina: FonteMistura.id,
      adversario: encontro.adversario,
      perguntas: novo.perguntas,
    );
    return true;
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
            // As misturadas contam no dia, não no boletim de uma disciplina.
            .registar(
              certa: resposta.certa,
              disciplina: partida.disciplina == FonteMistura.id
                  ? null
                  : partida.disciplina,
            ),
      );
    } finally {
      _aResponder = false;
    }
  }

  /// «Continuar»: a pergunta seguinte ou, depois da última, o fim.
  void seguinte() {
    final partida = state;
    if (partida == null || !partida.respondida) return;
    state = partida.seguinte();
  }

  /// O × a meio: a batalha não conta.
  void sair() => state = null;
}

final controladorDueloProvider =
    NotifierProvider<ControladorDuelo, PartidaDuelo?>(ControladorDuelo.new);

/// O encontro da última procura: À procura guarda-o e o Encontrámos
/// mostra-o.
class ControladorEncontro extends Notifier<Encontro?> {
  @override
  Encontro? build() => null;

  // Um setter não serve: o Notifier só muda o estado por métodos.
  // ignore: use_setters_to_change_properties
  void guardar(Encontro? encontro) => state = encontro;
}

final encontroProvider = NotifierProvider<ControladorEncontro, Encontro?>(
  ControladorEncontro.new,
);
