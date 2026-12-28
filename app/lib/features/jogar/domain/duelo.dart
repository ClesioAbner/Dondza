/// A batalha 1 contra 1 (Batalhas → Procurar → Duelo → VitoriaB).
library;

import '../../disciplinas/domain/pergunta_quiz.dart';
import 'jogador.dart';

export 'jogador.dart';

abstract final class RegrasDuelo {
  /// «7 perguntas, 15 segundos cada».
  static const perguntas = 7;
  static const segundos = 15;

  /// «6 contra 4» dá «+60 XP».
  static const xpPorCerta = 10;

  /// As disciplinas das batalhas (Batalhas): o id do banco e o nome curto.
  static const disciplinas = [
    (valor: 'mat', texto: 'Matemática'),
    (valor: 'por', texto: 'Português'),
    (valor: 'ger', texto: 'Cultura'),
  ];

  /// «Matemática», ou o id se não for de batalha.
  static String nomeDe(String disciplina) {
    for (final d in disciplinas) {
      if (d.valor == disciplina) return d.texto;
    }
    return disciplina;
  }
}

/// Como acabou uma batalha.
enum ResultadoDuelo {
  vitoria,
  derrota,
  empate;

  static ResultadoDuelo de(int tu, int adversario) => tu > adversario
      ? vitoria
      : tu < adversario
      ? derrota
      : empate;
}

/// Uma batalha que já acabou (Batalhas: «Vitória, 6 contra 4 em
/// Matemática»).
class BatalhaPassada {
  const BatalhaPassada({
    required this.adversario,
    required this.disciplina,
    required this.tu,
    required this.outro,
  });

  final Jogador adversario;

  /// O id (`mat`).
  final String disciplina;

  /// As certas de cada um.
  final int tu;
  final int outro;

  ResultadoDuelo get resultado => ResultadoDuelo.de(tu, outro);

  /// «Vitória», «Derrota» ou «Empate».
  String get titulo => switch (resultado) {
    ResultadoDuelo.vitoria => 'Vitória',
    ResultadoDuelo.derrota => 'Derrota',
    ResultadoDuelo.empate => 'Empate',
  };

  /// «6 contra 4 em Matemática».
  String get detalhe =>
      '$tu contra $outro em ${RegrasDuelo.nomeDe(disciplina)}';
}

/// Um duelo novo, como o servidor o manda: as perguntas sem a resposta
/// certa (regras do fluxo).
class DueloNovo {
  const DueloNovo({required this.id, required this.perguntas});

  final String id;
  final List<PerguntaQuiz> perguntas;
}

/// A correcção de uma resposta, que o servidor só manda depois de se
/// responder: a certa, e se o adversário acertou essa pergunta.
class RespostaDuelo {
  const RespostaDuelo({
    required this.escolhida,
    required this.indiceCerto,
    required this.adversarioCerta,
  });

  /// `null` se o tempo acabou sem resposta.
  final int? escolhida;
  final int indiceCerto;
  final bool adversarioCerta;

  bool get certa => escolhida == indiceCerto;
}

/// O estado de uma batalha: escolher → Verificar (ou o tempo acaba) →
/// certa ou errada → Continuar, até à 7.ª pergunta.
class PartidaDuelo {
  const PartidaDuelo({
    required this.id,
    required this.disciplina,
    required this.adversario,
    required this.perguntas,
    this.indice = 0,
    this.escolhida,
    this.resposta,
    this.pontosTu = 0,
    this.pontosAdversario = 0,
  });

  final String id;
  final String disciplina;
  final Jogador adversario;
  final List<PerguntaQuiz> perguntas;

  /// A pergunta em jogo (igual ao total quando acabou).
  final int indice;
  final int? escolhida;

  /// A correcção da pergunta em jogo, depois de responder.
  final RespostaDuelo? resposta;

  /// As certas de cada um até agora (o placar do topo).
  final int pontosTu;
  final int pontosAdversario;

  int get total => perguntas.length;
  bool get terminada => indice >= total;
  bool get respondida => resposta != null;
  PerguntaQuiz get atual => perguntas[indice];
  bool get ultima => indice == total - 1;

  /// O tempo acabou sem resposta.
  bool get esgotada => resposta != null && resposta!.escolhida == null;

  ResultadoDuelo get resultado => ResultadoDuelo.de(pontosTu, pontosAdversario);
  int get xp => pontosTu * RegrasDuelo.xpPorCerta;

  PartidaDuelo escolher(int opcao) =>
      terminada || respondida ? this : _copia(escolhida: opcao);

  PartidaDuelo corrigir(RespostaDuelo resposta) {
    if (terminada || respondida) return this;
    return _copia(
      escolhida: resposta.escolhida,
      resposta: resposta,
      pontosTu: pontosTu + (resposta.certa ? 1 : 0),
      pontosAdversario: pontosAdversario + (resposta.adversarioCerta ? 1 : 0),
    );
  }

  PartidaDuelo seguinte() => respondida ? _copia(indice: indice + 1) : this;

  /// Sem [escolhida] nem [resposta]: começa limpa (pergunta seguinte).
  PartidaDuelo _copia({
    int? indice,
    int? escolhida,
    RespostaDuelo? resposta,
    int? pontosTu,
    int? pontosAdversario,
  }) => PartidaDuelo(
    id: id,
    disciplina: disciplina,
    adversario: adversario,
    perguntas: perguntas,
    indice: indice ?? this.indice,
    escolhida: indice == null ? escolhida : null,
    resposta: indice == null ? resposta : null,
    pontosTu: pontosTu ?? this.pontosTu,
    pontosAdversario: pontosAdversario ?? this.pontosAdversario,
  );
}
