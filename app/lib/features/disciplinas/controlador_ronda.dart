import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../caminho/data/repositorio_marra.dart';
import '../jogar/aviso_jogar.dart';
import '../progresso/controlador_registo.dart';
import 'data/repositorio_quiz.dart';
import 'domain/fonte_ronda.dart';
import 'domain/ronda.dart';

/// Uma ronda em jogo: sorteia as perguntas, guarda a escolha, pede a
/// correcção ao repositório e avança. Cada resposta corrigida conta no
/// registo do dia (Progresso). «Jogar outra vez» sorteia de novo.
///
/// Uma Marra (passo do caminho) fica guardada no telemóvel a cada resposta:
/// se parar a meio, continua na mesma pergunta quando voltar.
class ControladorRonda extends AsyncNotifier<Ronda> {
  ControladorRonda(this.fonte);

  final FonteRonda fonte;

  /// Uma correcção a caminho: outro toque em «Verificar» não manda outra.
  bool _aVerificar = false;

  RepositorioQuiz get _repositorio => ref.read(repositorioQuizProvider);

  @override
  Future<Ronda> build() async {
    if (fonte case final FonteLicao licao) {
      final guardada = ref.read(marrasAMeioProvider)[licao.disciplina];
      if (guardada != null && guardada.em(licao.nivel, licao.passo)) {
        try {
          await _repositorio.retomar(licao, guardada.perguntas);
          return guardada.ronda;
        } on Object {
          // O passo mudou desde que parou: começa uma Marra nova.
          unawaited(_marras.apagar(licao.disciplina));
        }
      }
    }
    return Ronda(perguntas: await _repositorio.novaRonda(fonte));
  }

  ControladorMarras get _marras => ref.read(marrasAMeioProvider.notifier);

  Ronda? get _ronda => state.value;

  void escolher(int opcao) {
    final ronda = _ronda;
    if (ronda == null || _aVerificar) return;
    state = AsyncData(ronda.escolher(opcao));
  }

  /// Manda a escolha para correcção. Sem escolha, ou já corrigida, nada.
  Future<void> verificar() async {
    final ronda = _ronda;
    final escolhida = ronda?.escolhida;
    if (ronda == null || escolhida == null || ronda.verificada) return;
    if (_aVerificar) return;
    _aVerificar = true;
    try {
      final correcao = await _repositorio.verificar(ronda.atual.id, escolhida);
      if (!ref.mounted) return;
      final corrigida = ronda.corrigir(correcao);
      state = AsyncData(corrigida);
      if (fonte case final FonteLicao licao) {
        unawaited(
          _marras.guardar(
            licao.disciplina,
            MarraAMeio.daRonda(licao.nivel, licao.passo, corrigida),
          ),
        );
      }
      unawaited(
        ref
            .read(registoProvider.notifier)
            .registar(certa: correcao.certa, disciplina: fonte.disciplina),
      );
    } finally {
      _aVerificar = false;
    }
  }

  void seguinte() {
    final ronda = _ronda;
    if (ronda == null) return;
    final depois = ronda.seguinte();
    state = AsyncData(depois);
    if (depois.terminada && !ronda.terminada) _registarFim(depois);
  }

  /// A Marra acabou e já contou: deixa de estar a meio.
  Future<void> esquecer() async {
    if (fonte case final FonteLicao licao) {
      await _marras.apagar(licao.disciplina);
    }
  }

  /// A ronda acabou: num treino, deixa o aviso do JogarOk. As lições contam
  /// no Caminho ([ControladorCaminhos]); o XP e as respostas, no registo.
  void _registarFim(Ronda ronda) {
    if (fonte is! FonteTreino) return;
    ref
        .read(avisoJogarProvider.notifier)
        .mostrar('Treino guardado: +${ronda.xp} XP');
  }

  /// Uma ronda nova, com outras perguntas.
  void jogarOutraVez() => ref.invalidateSelf();
}

/// Recomeça sempre que se sai do jogo.
final controladorRondaProvider = AsyncNotifierProvider.autoDispose
    .family<ControladorRonda, Ronda, FonteRonda>(ControladorRonda.new);
