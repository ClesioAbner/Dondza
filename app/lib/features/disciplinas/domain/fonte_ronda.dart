import 'package:flutter/foundation.dart' show listEquals;

import '../../../core/nivel_trilha.dart';
import '../../caminho/domain/passo.dart';
import '../../mundo/domain/lugar.dart';

/// De onde vêm as perguntas de uma ronda.
sealed class FonteRonda {
  const FonteRonda();

  /// A disciplina das perguntas (`mat`, `geo`…), para o registo do dia.
  String get disciplina;
}

/// As perguntas de uma disciplina (Q_xxx).
final class FonteDisciplina extends FonteRonda {
  const FonteDisciplina(this.id);

  final String id;

  @override
  String get disciplina => id;

  @override
  bool operator ==(Object other) => other is FonteDisciplina && other.id == id;

  @override
  int get hashCode => Object.hash(FonteDisciplina, id);
}

/// Os 4 jogos de imagens do menu de Geografia.
enum ModoGeo {
  /// Que bandeira é? (GeoBandeira)
  bandeira('bandeira'),

  /// Toca na bandeira certa (GeoEscolhe)
  escolhe('escolhe'),

  /// Que país tem esta forma? (GeoMapa)
  mapa('mapa'),

  /// Em que país fica este monumento? (GeoCultura)
  cultura('cultura');

  const ModoGeo(this.caminho);

  /// O segmento da rota (`/disciplinas/geo/bandeira`).
  final String caminho;

  static ModoGeo? deCaminho(String? caminho) {
    for (final modo in values) {
      if (modo.caminho == caminho) return modo;
    }
    return null;
  }
}

/// Um jogo de Geografia.
final class FonteGeo extends FonteRonda {
  const FonteGeo(this.modo);

  final ModoGeo modo;

  @override
  String get disciplina => 'geo';

  @override
  bool operator ==(Object other) => other is FonteGeo && other.modo == modo;

  @override
  int get hashCode => Object.hash(FonteGeo, modo);
}

/// A Marra de um passo do caminho: as perguntas desse passo (secção 17).
/// Com [anterior], é uma repetição: primeiro as que falhou.
final class FonteLicao extends FonteRonda {
  const FonteLicao({
    required this.disciplina,
    required this.nivel,
    required this.passo,
    this.anterior,
  });

  @override
  final String disciplina;
  final NivelTrilha nivel;

  /// De 1 a 5.
  final int passo;

  /// A última Marra deste passo, se já o jogou.
  final TentativaPasso? anterior;

  /// O mesmo passo, sem olhar para a tentativa anterior.
  bool mesmoPasso(FonteLicao outra) =>
      outra.disciplina == disciplina &&
      outra.nivel == nivel &&
      outra.passo == passo;

  @override
  bool operator ==(Object other) =>
      other is FonteLicao && mesmoPasso(other) && other.anterior == anterior;

  @override
  int get hashCode =>
      Object.hash(FonteLicao, disciplina, nivel, passo, anterior);
}

/// Um treino (Praticar) ou as perguntas de uma batalha: até [quantidade]
/// perguntas de uma disciplina, por ordem de nível.
final class FonteTreino extends FonteRonda {
  const FonteTreino({required this.disciplina, required this.quantidade});

  @override
  final String disciplina;
  final int quantidade;

  @override
  bool operator ==(Object other) =>
      other is FonteTreino &&
      other.disciplina == disciplina &&
      other.quantidade == quantidade;

  @override
  int get hashCode => Object.hash(FonteTreino, disciplina, quantidade);
}

/// As perguntas da Batalha rápida: [quantidade] perguntas misturadas de
/// todas as disciplinas.
final class FonteMistura extends FonteRonda {
  const FonteMistura(this.quantidade);

  /// O id das perguntas misturadas, que não é de nenhuma disciplina.
  static const id = 'mistura';

  final int quantidade;

  @override
  String get disciplina => id;

  @override
  bool operator ==(Object other) =>
      other is FonteMistura && other.quantidade == quantidade;

  @override
  int get hashCode => Object.hash(FonteMistura, quantidade);
}

/// As cinco perguntas de um lugar da Volta ao mundo, com a fotografia.
final class FonteLugar extends FonteRonda {
  const FonteLugar(this.lugar);

  final Lugar lugar;

  @override
  String get disciplina => 'geo';

  @override
  bool operator ==(Object other) =>
      other is FonteLugar && other.lugar.id == lugar.id;

  @override
  int get hashCode => Object.hash(FonteLugar, lugar.id);
}

/// Um passo que a pessoa já passou: a disciplina (`mat`), o nível e o
/// número (1–5).
typedef PassoPassado = ({String disciplina, NivelTrilha nivel, int numero});

/// O Sozinho (`11-sozinho`): [quantidade] perguntas dos [passos] já
/// passados, misturadas. Não conta para os passos.
final class FonteSozinho extends FonteRonda {
  const FonteSozinho({
    required this.disciplina,
    required this.passos,
    required this.quantidade,
  });

  /// A disciplina escolhida, ou [FonteMistura.id] em «Tudo misturado».
  @override
  final String disciplina;
  final List<PassoPassado> passos;
  final int quantidade;

  @override
  bool operator ==(Object other) =>
      other is FonteSozinho &&
      other.disciplina == disciplina &&
      other.quantidade == quantidade &&
      listEquals(other.passos, passos);

  @override
  int get hashCode =>
      Object.hash(FonteSozinho, disciplina, quantidade, Object.hashAll(passos));
}
