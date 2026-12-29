/// A cultura do Duelo de bandeiras (`10-batalha-de-bandeiras`): quem acerta
/// a bandeira ganha uma pergunta sobre o país, que vale o carimbo; no fim,
/// todos vêem a curiosidade.
library;

/// Uma pergunta de cultura como está no banco, com a certa. Só o
/// repositório a vê: ao cliente chega uma `PerguntaQuiz`.
class PerguntaCultura {
  const PerguntaCultura({
    required this.codigo,
    required this.pais,
    required this.pergunta,
    required this.opcoes,
    required this.certa,
    required this.sabias,
    required this.imagem,
  });

  factory PerguntaCultura.fromJson(Map<String, Object?> json) =>
      PerguntaCultura(
        codigo: json['codigo']! as String,
        pais: json['pais']! as String,
        pergunta: json['pergunta']! as String,
        opcoes: (json['opcoes']! as List).cast<String>(),
        certa: json['certa']! as int,
        sabias: json['sabias']! as String,
        imagem: json['imagem']! as String,
      );

  /// O código do país (`ke`), que é também o id do carimbo.
  final String codigo;
  final String pais;
  final String pergunta;
  final List<String> opcoes;
  final int certa;

  /// A curiosidade que se mostra no fim, acerte-se ou não.
  final String sabias;

  /// A bandeira (`fl_mz.svg`) ou a fotografia do país (`pais_ke.jpg`).
  final String imagem;

  /// Uma fotografia, em `assets/img/lugares/`; a bandeira não.
  bool get temFotografia => !imagem.endsWith('.svg');

  /// O caminho para `Imagem`.
  String get ficheiro => temFotografia ? 'lugares/$imagem' : imagem;
}

/// O que se aprende no fim da pergunta de cultura.
class Curiosidade {
  const Curiosidade({
    required this.codigo,
    required this.pais,
    required this.sabias,
    this.daCarimbo = true,
  });

  final String codigo;
  final String pais;
  final String sabias;

  /// Se a pergunta valia o carimbo do país. A de Moçambique não: os
  /// carimbos de cá são das províncias, na Volta ao mundo.
  final bool daCarimbo;

  /// A primeira frase, em grande: «"Jambo" é olá, em suaíli.».
  String get titulo => _partes.$1;

  /// O resto, no balão do Dondo; `null` se a curiosidade tem uma frase só.
  String? get resto => _partes.$2;

  (String, String?) get _partes {
    final fim = sabias.indexOf('. ');
    if (fim < 0) return (sabias, null);
    return (sabias.substring(0, fim + 1), sabias.substring(fim + 2).trim());
  }
}

/// A correcção de uma pergunta do Duelo de bandeiras.
class RespostaBandeira {
  const RespostaBandeira({required this.indiceCerto, this.curiosidade});

  final int indiceCerto;

  /// Só nas perguntas de cultura.
  final Curiosidade? curiosidade;
}
