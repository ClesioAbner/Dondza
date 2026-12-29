import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../disciplinas/domain/pergunta_quiz.dart';
import '../mundo/controlador_mundo.dart';
import 'data/repositorio_salas.dart';
import 'domain/cultura.dart';
import 'domain/jogo_grupo.dart';

/// O fim da pergunta de cultura: a curiosidade e se ganhou o carimbo.
typedef FimCultura = ({Curiosidade curiosidade, bool ganhou});

/// A cultura no Duelo de bandeiras, entre uma bandeira e a seguinte: a
/// pergunta (escolher → Verificar → Continuar) e depois o fim
/// (`3-carimbado`).
class CulturaDuelo {
  const CulturaDuelo._({
    this.pergunta,
    this.escolhida,
    this.resposta,
    this.fim,
  });

  /// A pergunta, por responder.
  const CulturaDuelo.pergunta(PerguntaQuiz pergunta)
    : this._(pergunta: pergunta);

  /// Só o fim: a ronda já foi a pergunta de cultura (Moçambique).
  const CulturaDuelo.fim(FimCultura fim) : this._(fim: fim);

  final PerguntaQuiz? pergunta;
  final int? escolhida;
  final RespostaBandeira? resposta;

  /// Com ele, mostra-se o fim em vez da pergunta.
  final FimCultura? fim;

  bool get respondida => resposta != null;
  bool get certa => resposta?.indiceCerto == escolhida;
}

/// A pergunta de cultura em curso (`null` fora dela).
class ControladorCultura extends Notifier<CulturaDuelo?> {
  bool _aResponder = false;

  RepositorioSalas get _repositorio => ref.read(repositorioSalasProvider);

  @override
  CulturaDuelo? build() => null;

  /// Depois de acertar a bandeira de [partida]: pede a pergunta do país.
  /// Devolve `false` se o país não a tem (segue-se para a bandeira
  /// seguinte).
  Future<bool> abrir(PartidaGrupo partida) async {
    final pergunta = await _repositorio.cultura(partida.id, partida.atual.id);
    if (pergunta == null) return false;
    state = CulturaDuelo.pergunta(pergunta);
    return true;
  }

  /// A ronda já era de cultura: mostra logo o fim.
  void mostrar(Curiosidade curiosidade, {required bool ganhou}) =>
      state = CulturaDuelo.fim((curiosidade: curiosidade, ganhou: ganhou));

  void escolher(int opcao) {
    final cultura = state;
    final pergunta = cultura?.pergunta;
    if (pergunta == null || cultura!.respondida || _aResponder) return;
    state = CulturaDuelo._(pergunta: pergunta, escolhida: opcao);
  }

  /// «Verificar»: se acertou, o carimbo vai logo para o passaporte.
  Future<void> verificar(String jogo) async {
    final cultura = state;
    final pergunta = cultura?.pergunta;
    final escolhida = cultura?.escolhida;
    if (pergunta == null || escolhida == null || cultura!.respondida) return;
    if (_aResponder) return;
    _aResponder = true;
    try {
      final resposta = await _repositorio.responderCultura(
        jogo,
        pergunta.id,
        escolhida,
      );
      // Saiu entretanto.
      if (!identical(state, cultura)) return;
      state = CulturaDuelo._(
        pergunta: pergunta,
        escolhida: escolhida,
        resposta: resposta,
      );
      final curiosidade = resposta.curiosidade;
      if (escolhida == resposta.indiceCerto &&
          curiosidade != null &&
          curiosidade.daCarimbo) {
        unawaited(
          ref.read(voltaProvider.notifier).carimbar(curiosidade.codigo),
        );
      }
    } finally {
      _aResponder = false;
    }
  }

  /// «Continuar» depois de verificar: o fim.
  void verFim() {
    final cultura = state;
    final curiosidade = cultura?.resposta?.curiosidade;
    if (cultura == null || curiosidade == null) return;
    state = CulturaDuelo.fim((curiosidade: curiosidade, ganhou: cultura.certa));
  }

  /// «Próxima bandeira», ou o × a meio.
  void fechar() => state = null;
}

final controladorCulturaProvider =
    NotifierProvider<ControladorCultura, CulturaDuelo?>(ControladorCultura.new);
