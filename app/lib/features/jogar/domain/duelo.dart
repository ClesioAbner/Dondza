/// A batalha 1 contra 1 (Jogar → À procura → Encontrámos → Duelo →
/// VitoriaB).
library;

import '../../disciplinas/domain/pergunta_quiz.dart';
import '../../disciplinas/domain/ronda.dart';
import 'desafio.dart';
import 'jogador.dart';

export 'desafio.dart';
export 'jogador.dart';

abstract final class RegrasDuelo {
  /// «10 perguntas misturadas», 15 segundos cada.
  static const perguntas = 10;
  static const segundos = 15;

  /// Quanto dura a procura. A meio, aceita-se alguém de outro nível; no
  /// fim, joga-se contra o Dondo.
  static const procura = Duration(seconds: 10);

  /// Depois de os dois responderem, a certa fica à vista este tempo.
  static const mostrarCerta = Duration(milliseconds: 1500);

  /// Sem rede, tenta-se voltar durante este tempo, de [tentarDeNovo] em
  /// [tentarDeNovo].
  static const voltarRede = Duration(seconds: 15);
  static const tentarDeNovo = Duration(seconds: 3);

  /// As disciplinas das salas: o id do banco e o nome curto.
  static const disciplinas = [
    (valor: 'mat', texto: 'Matemática'),
    (valor: 'por', texto: 'Português'),
    (valor: 'ger', texto: 'Cultura'),
  ];

  /// «Matemática», ou o id se não for de sala.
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

/// Quem a procura encontrou: o adversário (ou o [Jogador.dondo]) e o
/// teu nível e vitórias, como o servidor os manda.
class Encontro {
  const Encontro({
    required this.adversario,
    required this.nivel,
    required this.vitorias,
    this.desafio,
  });

  final Jogador adversario;

  /// Um desafio a um amigo que não está ligado (ou recebido): cada um joga
  /// quando pode.
  final Desafio? desafio;

  /// O teu nível («Iniciante») e as tuas vitórias.
  final String nivel;
  final int vitorias;

  /// Ninguém apareceu: é treino com o Dondo e não conta para a liga.
  bool get treino => adversario.bot;
}

/// Um duelo novo, como o servidor o manda: as perguntas sem a resposta
/// certa (regras do fluxo).
class DueloNovo {
  const DueloNovo({required this.id, required this.perguntas});

  final String id;
  final List<PerguntaQuiz> perguntas;
}

/// A correcção de uma resposta, que o servidor só manda quando os dois
/// responderam (ou o tempo acabou): a certa, a explicação e se o
/// adversário acertou essa pergunta.
class RespostaDuelo {
  const RespostaDuelo({
    required this.escolhida,
    required this.indiceCerto,
    required this.adversarioCerta,
    this.explicacao,
  });

  /// `null` se o tempo acabou sem resposta.
  final int? escolhida;
  final int indiceCerto;

  /// `null` se o adversário ainda não jogou (um desafio à espera dele).
  final bool? adversarioCerta;
  final String? explicacao;

  bool get certa => escolhida == indiceCerto;
}

/// O estado de uma batalha (`8-batalha`): tocar numa resposta envia-a logo
/// → à espera do outro → a certa durante 1,5 s → a pergunta seguinte, até
/// à 10.ª.
class PartidaDuelo {
  const PartidaDuelo({
    required this.id,
    required this.disciplina,
    required this.adversario,
    required this.perguntas,
    this.indice = 0,
    this.escolhida,
    this.resposta,
    this.marcasTu = const [],
    this.marcasAdversario = const [],
    this.erradas = const [],
    this.desafio,
  });

  final String id;
  final String disciplina;
  final Jogador adversario;
  final List<PerguntaQuiz> perguntas;

  /// A pergunta em jogo (igual ao total quando acabou).
  final int indice;

  /// A resposta enviada, à espera da correcção.
  final int? escolhida;

  /// A correcção da pergunta em jogo.
  final RespostaDuelo? resposta;

  /// Uma marca por pergunta já corrigida, de cada um: os traços do fim.
  final List<bool> marcasTu;
  final List<bool> marcasAdversario;

  /// As que falhaste, para «Rever as que falhei».
  final List<RespostaDada> erradas;

  /// O desafio, se for um (cada um joga quando pode).
  final Desafio? desafio;

  /// Um desafio que o amigo ainda não jogou: não há certas dele para
  /// mostrar, e o fim é «Já jogaste. Falta Nelson.».
  bool get semAdversario => desafio != null && !desafio!.amigoJogou;

  int get total => perguntas.length;
  bool get terminada => indice >= total;
  bool get respondida => resposta != null;
  PerguntaQuiz get atual => perguntas[indice];
  bool get ultima => indice == total - 1;

  /// Já respondeu e espera pelo adversário (ou pelo fim do tempo).
  bool get aEsperar => escolhida != null && resposta == null;

  /// O tempo acabou sem resposta.
  bool get esgotada => resposta != null && resposta!.escolhida == null;

  /// As certas de cada um até agora.
  int get pontosTu => marcasTu.where((certa) => certa).length;
  int get pontosAdversario => marcasAdversario.where((certa) => certa).length;

  ResultadoDuelo get resultado => ResultadoDuelo.de(pontosTu, pontosAdversario);

  /// Envia [opcao]: depois disso já não se muda.
  PartidaDuelo escolher(int opcao) =>
      terminada || respondida || escolhida != null
      ? this
      : _copia(escolhida: opcao);

  PartidaDuelo corrigir(RespostaDuelo resposta) {
    if (terminada || respondida) return this;
    return _copia(
      escolhida: resposta.escolhida,
      resposta: resposta,
      marcasTu: [...marcasTu, resposta.certa],
      marcasAdversario: [...marcasAdversario, ?resposta.adversarioCerta],
      erradas: resposta.certa
          ? erradas
          : [
              ...erradas,
              RespostaDada(
                pergunta: atual,
                correcao: Correcao(
                  // Sem resposta (o tempo acabou): nenhuma fica marcada.
                  escolhida: resposta.escolhida ?? -1,
                  indiceCerto: resposta.indiceCerto,
                  explicacao: resposta.explicacao,
                ),
              ),
            ],
    );
  }

  PartidaDuelo seguinte() => respondida ? _copia(indice: indice + 1) : this;

  /// A rede não voltou a tempo: as perguntas que faltam contam como
  /// erradas e a batalha acaba.
  PartidaDuelo semRede() => PartidaDuelo(
    id: id,
    disciplina: disciplina,
    adversario: adversario,
    perguntas: perguntas,
    indice: total,
    marcasTu: [
      ...marcasTu,
      for (var i = marcasTu.length; i < total; i++) false,
    ],
    marcasAdversario: marcasAdversario,
    erradas: erradas,
    desafio: desafio,
  );

  /// Sem [escolhida] nem [resposta]: começa limpa (pergunta seguinte).
  PartidaDuelo _copia({
    int? indice,
    int? escolhida,
    RespostaDuelo? resposta,
    List<bool>? marcasTu,
    List<bool>? marcasAdversario,
    List<RespostaDada>? erradas,
  }) => PartidaDuelo(
    id: id,
    disciplina: disciplina,
    adversario: adversario,
    perguntas: perguntas,
    indice: indice ?? this.indice,
    escolhida: indice == null ? (escolhida ?? this.escolhida) : null,
    resposta: indice == null ? (resposta ?? this.resposta) : null,
    marcasTu: marcasTu ?? this.marcasTu,
    marcasAdversario: marcasAdversario ?? this.marcasAdversario,
    erradas: erradas ?? this.erradas,
    desafio: desafio,
  );
}
