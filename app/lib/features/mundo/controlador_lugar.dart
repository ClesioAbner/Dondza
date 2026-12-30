import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'domain/sessao_lugar.dart';

/// As perguntas de um lugar no ecrã e o carimbo, se esta ida o deu.
class EstadoLugar {
  const EstadoLugar(this.sessao, {this.carimbo});

  final SessaoLugar sessao;

  /// A zona carimbada ao acertar a última pergunta dela (`5-carimbado`).
  final Zona? carimbo;

  EstadoLugar com(SessaoLugar sessao) => EstadoLugar(sessao, carimbo: carimbo);
}

/// A sorte que baralha as respostas das que voltam. Os testes fixam-na.
final sorteMundoProvider = Provider<Random>((_) => Random());

/// Uma ida às perguntas de um lugar: só as que faltam (num lugar feito,
/// as seis outra vez, sem mudar nada). Cada certa guarda-se logo.
class ControladorLugar extends AsyncNotifier<EstadoLugar> {
  ControladorLugar(this.id);

  final String id;

  @override
  Future<EstadoLugar> build() async {
    // Lê uma vez: acertar muda a volta, mas não recomeça a ida.
    final volta = await ref.read(voltaProvider.future);
    final lugar = volta.lugar(id);
    if (lugar == null) throw StateError('Lugar desconhecido: $id');
    final faltam = volta.faltamDe(lugar);
    return EstadoLugar(
      faltam.isEmpty
          ? SessaoLugar(lugar: lugar, perguntas: lugar.perguntas, revisao: true)
          : SessaoLugar(lugar: lugar, perguntas: faltam),
    );
  }

  void _mudar(SessaoLugar Function(SessaoLugar) mudanca) {
    final atual = state.value;
    if (atual == null) return;
    state = AsyncData(atual.com(mudanca(atual.sessao)));
  }

  void escolher(int resposta) => _mudar((s) => s.escolher(resposta));

  void escolherProvincia(String nome) =>
      _mudar((s) => s.escolherProvincia(nome));

  /// «Confirmar». Se acertou, fica certa para sempre (e pode vir o
  /// carimbo da zona).
  Future<void> confirmar() async {
    final atual = state.value;
    if (atual == null || !atual.sessao.podeConfirmar) return;
    final sessao = atual.sessao.confirmar();
    state = AsyncData(atual.com(sessao));
    if (!sessao.certa || sessao.revisao) return;
    final carimbo = await ref
        .read(voltaProvider.notifier)
        .acertar(sessao.atual);
    if (carimbo != null && ref.mounted) {
      state = AsyncData(EstadoLugar(state.value!.sessao, carimbo: carimbo));
    }
  }

  void seguinte() => _mudar((s) => s.seguinte());

  /// «Tentar outra vez»: as que falharam, com as respostas baralhadas.
  void outraVez() {
    final sorte = ref.read(sorteMundoProvider);
    _mudar(
      (s) => s.outraVez(
        (quantas) => [for (var i = 0; i < quantas; i++) i]..shuffle(sorte),
      ),
    );
  }
}

final controladorLugarProvider = AsyncNotifierProvider.autoDispose
    .family<ControladorLugar, EstadoLugar, String>(
      ControladorLugar.new,
      retry: (_, _) => null,
    );
