/// Um jogo a quatro: o de uma sala com amigos ou o Duelo de bandeiras
/// (Duelo4). As mesmas regras do quiz (escolher → Verificar → Continuar),
/// com os pontos de todos no topo e o Pódio no fim.
library;

import '../../disciplinas/domain/pergunta_quiz.dart';
import '../../jogar/domain/jogador.dart';
import 'cultura.dart';
import 'sala.dart';

/// De onde vem o jogo.
sealed class OrigemJogo {
  const OrigemJogo();

  /// Segundos por pergunta; `null` é sem relógio (o Duelo4 não o mostra).
  int? get segundos;

  /// «Português» ou «Duelo de bandeiras».
  String get nome;

  /// O que mede o jogo no Pódio: «10 perguntas», «8 rondas».
  String medida(int total);

  /// As perguntas são bandeiras («De que país é?»).
  bool get bandeiras;
}

/// O jogo de uma sala, com as regras escolhidas em CriarSala.
class JogoDaSala extends OrigemJogo {
  const JogoDaSala({required this.codigo, required this.config});

  final String codigo;
  final ConfigSala config;

  @override
  int get segundos => config.segundos;

  @override
  String get nome => config.nomeDisciplina;

  @override
  String medida(int total) => config.bandeiras
      ? (total == 1 ? '1 bandeira' : '$total bandeiras')
      : (total == 1 ? '1 pergunta' : '$total perguntas');

  @override
  bool get bandeiras => config.bandeiras;

  @override
  bool operator ==(Object other) =>
      other is JogoDaSala && other.codigo == codigo && other.config == config;

  @override
  int get hashCode => Object.hash(codigo, config);
}

/// O Duelo de bandeiras: «4 amigos, 8 rondas». «De que país é?» e, a quem
/// acerta, uma pergunta de cultura que vale o carimbo do país.
class DueloBandeiras extends OrigemJogo {
  const DueloBandeiras();

  static const rondas = 8;

  @override
  int? get segundos => null;

  @override
  String get nome => 'Duelo de bandeiras';

  @override
  String medida(int total) => total == 1 ? '1 ronda' : '$total rondas';

  @override
  bool get bandeiras => true;

  @override
  bool operator ==(Object other) => other is DueloBandeiras;

  @override
  int get hashCode => (DueloBandeiras).hashCode;
}

/// O que o servidor manda ao começar: as perguntas, sem a resposta certa.
class JogoNovo {
  const JogoNovo({
    required this.id,
    required this.jogadores,
    required this.perguntas,
  });

  final String id;

  /// Tu primeiro.
  final List<Jogador> jogadores;
  final List<PerguntaQuiz> perguntas;
}

/// A correcção de uma pergunta: onde estava a certa e quem mais acertou.
class RespostaGrupo {
  const RespostaGrupo({
    required this.escolhida,
    required this.indiceCerto,
    required this.outrosCertos,
    this.curiosidade,
  });

  /// `null`: o tempo acabou.
  final int? escolhida;
  final int indiceCerto;

  /// Os ids dos outros jogadores que acertaram.
  final Set<String> outrosCertos;

  /// Quando a pergunta era de cultura (a bandeira de Moçambique, no Duelo
  /// de bandeiras): o que se mostra a seguir.
  final Curiosidade? curiosidade;

  bool get certa => escolhida == indiceCerto;
}

/// Um lugar da classificação final.
typedef Classificado = ({Jogador jogador, int pontos, int lugar});

/// O jogo em curso, do lado da app.
class PartidaGrupo {
  const PartidaGrupo({
    required this.id,
    required this.origem,
    required this.jogadores,
    required this.perguntas,
    this.indice = 0,
    this.escolhida,
    this.resposta,
    this.pontos = const {},
  });

  final String id;
  final OrigemJogo origem;
  final List<Jogador> jogadores;
  final List<PerguntaQuiz> perguntas;

  /// A pergunta em jogo (igual ao total quando acabou).
  final int indice;
  final int? escolhida;
  final RespostaGrupo? resposta;

  /// As certas de cada jogador (pelo id).
  final Map<String, int> pontos;

  int get total => perguntas.length;
  bool get terminada => indice >= total;
  bool get respondida => resposta != null;
  PerguntaQuiz get atual => perguntas[indice];
  bool get ultima => indice == total - 1;

  /// De 0 a 1: as perguntas já respondidas.
  double get progresso => total == 0 ? 0 : indice / total;

  /// O tempo acabou sem resposta.
  bool get esgotada => resposta != null && resposta!.escolhida == null;

  int pontosDe(Jogador jogador) => pontos[jogador.id] ?? 0;

  /// Do primeiro ao último. Quem tem os mesmos pontos fica no mesmo lugar
  /// (1, 2, 2, 4) e pela ordem de chegada.
  List<Classificado> get classificacao {
    final ordem = [...jogadores.indexed]
      ..sort((a, b) {
        final pontos = pontosDe(b.$2).compareTo(pontosDe(a.$2));
        return pontos != 0 ? pontos : a.$1.compareTo(b.$1);
      });
    final lista = <Classificado>[];
    for (final (i, (_, jogador)) in ordem.indexed) {
      final pontos = pontosDe(jogador);
      final empatado = i > 0 && lista[i - 1].pontos == pontos;
      lista.add((
        jogador: jogador,
        pontos: pontos,
        lugar: empatado ? lista[i - 1].lugar : i + 1,
      ));
    }
    return lista;
  }

  int get lugarDeTu => classificacao.firstWhere((c) => c.jogador.souEu).lugar;

  PartidaGrupo escolher(int opcao) =>
      terminada || respondida ? this : _copia(escolhida: opcao);

  PartidaGrupo corrigir(RespostaGrupo resposta) {
    if (terminada || respondida) return this;
    return _copia(
      escolhida: resposta.escolhida,
      resposta: resposta,
      pontos: {
        for (final jogador in jogadores)
          jogador.id:
              pontosDe(jogador) +
              ((jogador.souEu
                      ? resposta.certa
                      : resposta.outrosCertos.contains(jogador.id))
                  ? 1
                  : 0),
      },
    );
  }

  PartidaGrupo seguinte() => respondida ? _copia(indice: indice + 1) : this;

  /// Sem [escolhida] nem [resposta]: começa limpa (pergunta seguinte).
  PartidaGrupo _copia({
    int? indice,
    int? escolhida,
    RespostaGrupo? resposta,
    Map<String, int>? pontos,
  }) => PartidaGrupo(
    id: id,
    origem: origem,
    jogadores: jogadores,
    perguntas: perguntas,
    indice: indice ?? this.indice,
    escolhida: indice == null ? escolhida : null,
    resposta: indice == null ? resposta : null,
    pontos: pontos ?? this.pontos,
  );
}
