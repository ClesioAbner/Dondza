import 'jogador.dart';

/// Um amigo da lista do «Desafia um amigo», com o resultado da última
/// batalha entre os dois (`null` se nunca jogaram).
class Amigo {
  const Amigo({required this.jogador, this.ultima});

  final Jogador jogador;

  /// As tuas certas e as dele na última batalha.
  final ({int tu, int ele})? ultima;

  GrupoFrases get grupo => switch (ultima) {
    null => GrupoFrases.nuncaJogaram,
    (:final tu, :final ele) when tu > ele => GrupoFrases.ganhouAUltima,
    (:final tu, :final ele) when tu < ele => GrupoFrases.perdeuAUltima,
    _ => GrupoFrases.empate,
  };

  /// A linha por cima da folha: o resumo da última batalha.
  String get resumo {
    final nome = jogador.nome;
    return switch (ultima) {
      null => 'Ainda não jogaste com $nome.',
      (:final tu, :final ele) when tu > ele =>
        'Da última vez, ganhaste $tu a $ele.',
      (:final tu, :final ele) when tu < ele => '$nome ganhou-te $ele a $tu.',
      (:final tu, ele: _) => 'Da última vez, empataram $tu a $tu.',
    };
  }

  /// Quem te ganhou a última vez aparece primeiro; os outros ficam pela
  /// ordem em que vieram.
  static List<Amigo> ordenar(List<Amigo> amigos) => [
    ...amigos.where((a) => a.grupo == GrupoFrases.perdeuAUltima),
    ...amigos.where((a) => a.grupo != GrupoFrases.perdeuAUltima),
  ];
}

/// Os grupos de `assets/data/jogar/frases_desafio.json`, pelo resultado da
/// última batalha (visto por ti).
enum GrupoFrases {
  perdeuAUltima('perdeu_a_ultima'),
  ganhouAUltima('ganhou_a_ultima'),
  empate('empate'),
  nuncaJogaram('nunca_jogaram');

  const GrupoFrases(this.chave);

  final String chave;
}

/// As frases prontas do desafio. Só estas: nunca texto livre, porque há
/// menores na app.
class FrasesDesafio {
  const FrasesDesafio(this._porGrupo);

  factory FrasesDesafio.fromJson(Map<String, Object?> json) => FrasesDesafio({
    for (final grupo in GrupoFrases.values)
      grupo: [
        for (final frase in (json[grupo.chave] as List? ?? const []))
          frase as String,
      ],
  });

  final Map<GrupoFrases, List<String>> _porGrupo;

  /// As frases de [grupo] (pelo menos uma).
  List<String> de(GrupoFrases grupo) {
    final frases = _porGrupo[grupo] ?? const [];
    return frases.isEmpty ? const ['Vamos jogar?'] : frases;
  }
}
