import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../lesson/fluxo_licao.dart';
import 'controlador_partida.dart';
import 'data/repositorio_desafios.dart';
import 'domain/batalha.dart';
import 'domain/revisao_partida.dart';

/// Liga o [ControladorPartida] à navegação da batalha 1 contra 1:
/// J01 → K02 → K03 → K04 → K08 → … → K05.
class FluxoBatalha {
  const FluxoBatalha(this.context, this.ref);

  final BuildContext context;
  final WidgetRef ref;

  ControladorPartida get _match => ref.read(partidaProvider.notifier);

  /// «Jogar agora», «Batalha rápida»: procura um adversário (K02), ou
  /// mostra o F27 se não houver rede.
  void quick() {
    context
        .push<void>(
          ref.read(ligadoProvider) ? Rotas.procurar : Rotas.semLigacao,
        )
        .ignore();
  }

  /// Desafia [personId] e mostra o frente a frente (K03). Do K02 o K03
  /// fica no lugar dele ([replace]).
  Future<void> challenge(
    String personId, {
    String? category,
    bool replace = false,
  }) async {
    await _match.start(personId, category: category);
    if (!context.mounted) return;
    if (replace) {
      context.pushReplacement(Rotas.versus);
    } else {
      context.push<void>(Rotas.versus).ignore();
    }
  }

  /// K01 «Jogar»: continua uma batalha por turnos, já na pergunta.
  Future<void> resume(Batalha battle) async {
    await _match.resume(battle);
    if (context.mounted) context.go(Rotas.batalhaPergunta);
  }

  /// K03 «Começar».
  void begin() => context.go(Rotas.batalhaPergunta);

  /// Resposta (ou tempo esgotado, com [choice] `null`): K08.
  void answer(int? choice, int seconds) {
    _match.answer(choice, seconds);
    final right = ref.read(partidaProvider)?.mine.lastOrNull ?? false;
    if (right) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
    context.go(Rotas.ronda);
  }

  /// Ajuda «Saltar»: a ronda não conta e passa-se à seguinte.
  void skip() {
    _match.skip();
    next();
  }

  /// K08 «Próxima ronda» / «Ver resultado final».
  void next() {
    final finished = ref.read(partidaProvider)?.finished ?? true;
    context.go(finished ? Rotas.batalhaResultado : Rotas.batalhaPergunta);
  }

  /// K05 «Rever as 2 que erraste»: as perguntas erradas, uma a uma, no
  /// painel do erro (B12); no fim volta à lista (K01).
  void review() {
    final match = ref.read(partidaProvider);
    if (match == null || match.wrongRounds.isEmpty) return;
    final topic = ref
        .read(catalogoTemasProvider)
        .value
        ?.byId(match.category)
        .shortName
        .toUpperCase();
    FluxoLicao(
      context,
      ref,
    ).review(match.reviewLesson(topic ?? ''), match.reviewChoices);
  }

  /// Sai da batalha para a lista (K01).
  void exit() {
    _match.quit();
    context.go(Rotas.batalhas);
  }
}
