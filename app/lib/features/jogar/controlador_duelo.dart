import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../disciplinas/domain/fonte_ronda.dart';
import '../progresso/controlador_registo.dart';
import 'data/repositorio_duelos.dart';
import 'domain/duelo.dart';

/// A batalha 1 contra 1 em jogo (`null` fora de uma batalha). Fica depois
/// do fim, para o resultado a mostrar.
///
/// Tocar numa resposta envia-a logo ([responder]); a correcção chega
/// quando os dois responderam. A certa fica à vista
/// [RegrasDuelo.mostrarCerta] e segue-se sozinho para a pergunta seguinte.
class ControladorDuelo extends Notifier<PartidaDuelo?> {
  /// Uma resposta a caminho: outro toque (ou o tempo a acabar) não manda
  /// outra.
  bool _aResponder = false;

  /// A certa à vista, antes de seguir.
  Timer? _mostrar;

  RepositorioDuelos get _repositorio => ref.read(repositorioDuelosProvider);

  @override
  PartidaDuelo? build() {
    ref.onDispose(() => _mostrar?.cancel());
    return null;
  }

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
      desafio: encontro.desafio,
    );
    return true;
  }

  /// Um desafio a um amigo: as mesmas 10 perguntas para os dois. Se ele
  /// estiver ligado, é ao mesmo tempo; se não, cada um joga quando pode.
  Future<bool> comecarDesafio(Desafio desafio) => comecar(
    Encontro(
      adversario: desafio.amigo,
      // O nível e as vitórias só aparecem no Encontrámos, que aqui não há.
      nivel: '',
      vitorias: 0,
      desafio: desafio.ligado ? null : desafio,
    ),
  );

  /// Tocar numa resposta: vai logo, sem «Confirmar».
  Future<void> responder(int opcao) => _responder(opcao);

  /// O tempo acabou: conta como errada.
  Future<void> esgotar() => _responder(null);

  Future<void> _responder(int? escolhida) async {
    final partida = state;
    if (partida == null || partida.terminada || partida.respondida) return;
    if (_aResponder) return;
    _aResponder = true;
    final enviada = escolhida == null ? partida : partida.escolher(escolhida);
    state = enviada;
    try {
      final resposta = await _comRede(
        () => _repositorio.responder(partida.id, partida.atual.id, escolhida),
      );
      // Saiu da batalha entretanto.
      if (state?.id != partida.id) return;
      if (resposta == null) {
        state = enviada.semRede();
        return;
      }
      state = enviada.corrigir(resposta);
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
      _mostrar?.cancel();
      _mostrar = Timer(RegrasDuelo.mostrarCerta, seguinte);
    } finally {
      _aResponder = false;
    }
  }

  /// Se a rede cai, tenta voltar durante [RegrasDuelo.voltarRede]. Devolve
  /// `null` se não conseguiu.
  Future<T?> _comRede<T>(Future<T> Function() pedido) async {
    // 15 s, de 3 em 3: cinco esperas depois da primeira tentativa.
    final esperas =
        RegrasDuelo.voltarRede.inSeconds ~/ RegrasDuelo.tentarDeNovo.inSeconds;
    for (var i = 0; ; i++) {
      try {
        return await pedido();
      } on Object {
        if (i >= esperas) return null;
        await Future<void>.delayed(RegrasDuelo.tentarDeNovo);
      }
    }
  }

  /// A pergunta seguinte ou, depois da última, o fim.
  void seguinte() {
    _mostrar?.cancel();
    final partida = state;
    if (partida == null || !partida.respondida) return;
    state = partida.seguinte();
  }

  /// Sair a meio (depois de confirmar): conta como derrota.
  void sair() {
    _mostrar?.cancel();
    final partida = state;
    if (partida != null && !partida.terminada) {
      unawaited(_repositorio.desistir(partida.id).catchError((_) {}));
    }
    state = null;
  }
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
