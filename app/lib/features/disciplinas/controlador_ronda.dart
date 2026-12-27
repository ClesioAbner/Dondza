import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/relogio.dart';
import '../jogar/controlador_atividade.dart';
import '../jogar/domain/atividade.dart';
import '../progresso/controlador_registo.dart';
import 'data/repositorio_quiz.dart';
import 'domain/fonte_ronda.dart';
import 'domain/ronda.dart';

/// Uma ronda em jogo: sorteia as perguntas, guarda a escolha, pede a
/// correcção ao repositório e avança. Cada resposta corrigida conta no
/// registo do dia (Progresso). «Jogar outra vez» sorteia de novo.
class ControladorRonda extends AsyncNotifier<Ronda> {
  ControladorRonda(this.fonte);

  final FonteRonda fonte;

  /// Uma correcção a caminho: outro toque em «Verificar» não manda outra.
  bool _aVerificar = false;

  RepositorioQuiz get _repositorio => ref.read(repositorioQuizProvider);

  @override
  Future<Ronda> build() async =>
      Ronda(perguntas: await _repositorio.novaRonda(fonte));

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
      state = AsyncData(ronda.corrigir(correcao));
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
    if (depois.terminada && !ronda.terminada) unawaited(_registarFim(depois));
  }

  /// A ronda acabou: entra na lista «Hoje» da aba Jogar e, num treino, deixa
  /// o aviso do JogarOk. As lições contam no Caminho ([ControladorCaminhos]).
  Future<void> _registarFim(Ronda ronda) async {
    final fonte = this.fonte;
    if (fonte is FonteLicao) return;
    final atividade = ref.read(atividadeProvider.notifier);
    final hora = ref.read(relogioProvider)();
    // O aviso não precisa do nome: fica logo pronto para o regresso.
    if (fonte is FonteTreino) {
      ref
          .read(avisoJogarProvider.notifier)
          .mostrar('Treino guardado · +${ronda.xp} XP');
    }
    final nome = fonte is FonteGeo
        ? 'Geografia'
        : await ref
              .read(disciplinaProvider(fonte.disciplina).future)
              .then((d) => d?.nome ?? '', onError: (Object _) => '');
    if (fonte is FonteTreino) {
      await atividade.registar(
        Atividade.treino(
          disciplina: nome,
          certas: ronda.acertos,
          total: ronda.total,
          xp: ronda.xp,
          hora: hora,
        ),
      );
    } else {
      await atividade.registar(
        Atividade.ronda(
          disciplina: nome,
          certas: ronda.acertos,
          total: ronda.total,
          xp: ronda.xp,
          hora: hora,
        ),
      );
    }
  }

  /// Uma ronda nova, com outras perguntas.
  void jogarOutraVez() => ref.invalidateSelf();
}

/// Recomeça sempre que se sai do jogo.
final controladorRondaProvider = AsyncNotifierProvider.autoDispose
    .family<ControladorRonda, Ronda, FonteRonda>(ControladorRonda.new);
