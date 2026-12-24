/// Uma pergunta de escolha múltipla do jogo e o seu lugar na ronda.
library;

import '../../../design/componentes/opcao_resposta.dart';

class PerguntaJogo {
  const PerguntaJogo({
    required this.id,
    required this.enunciado,
    required this.opcoes,
    required this.correta,
  });

  factory PerguntaJogo.fromJson(Map<String, Object?> json) {
    return PerguntaJogo(
      id: json['id']! as String,
      enunciado: json['enunciado']! as String,
      opcoes: [for (final o in json['opcoes']! as List<Object?>) o! as String],
      correta: json['correta']! as int,
    );
  }

  /// Estável: nunca muda depois de publicado (regras do fluxo).
  final String id;
  final String enunciado;
  final List<String> opcoes;

  /// Índice da opção certa em [opcoes].
  final int correta;
}

/// A pergunta [numero] de [total] da ronda.
class PerguntaEmJogo {
  const PerguntaEmJogo({
    required this.pergunta,
    required this.numero,
    required this.total,
  });

  factory PerguntaEmJogo.fromJson(Map<String, Object?> json) {
    return PerguntaEmJogo(
      pergunta: PerguntaJogo.fromJson(
        json['pergunta']! as Map<String, Object?>,
      ),
      numero: json['numero']! as int,
      total: json['total']! as int,
    );
  }

  final PerguntaJogo pergunta;
  final int numero;
  final int total;

  /// «3/5».
  String get contador => '$numero/$total';

  /// De 0 a 1, para a barra do topo.
  double get progresso => numero / total;
}

/// O que o aluno fez na pergunta: que opção escolheu e se já verificou.
class EstadoPergunta {
  const EstadoPergunta({this.escolhida, this.verificada = false});

  static const inicial = EstadoPergunta();

  final int? escolhida;
  final bool verificada;

  /// Como se desenha a opção [indice], sendo [correta] a certa.
  EstadoOpcao estadoDe(int indice, {required int correta}) {
    if (!verificada) {
      return indice == escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
    }
    if (indice == correta) return EstadoOpcao.certa;
    if (indice == escolhida) return EstadoOpcao.errada;
    return EstadoOpcao.normal;
  }
}
