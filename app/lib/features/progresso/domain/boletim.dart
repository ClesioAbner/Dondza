/// O boletim do mês: uma nota de 0 a 20 por disciplina, a média e o
/// carimbo (`actualizacao-fluxo → 5-progresso/3-ao-descer`).
library;

import '../../../core/relogio.dart';
import 'registo_estudo.dart';

/// As regras do boletim.
abstract final class RegrasBoletim {
  /// Com menos respostas a nota ainda não diz nada: a disciplina fica de
  /// fora.
  static const minimoRespostas = 10;

  /// A nota mais alta.
  static const escala = 20;

  /// Desta nota para cima, a nota está positiva (verde).
  static const positiva = 10;
}

/// O carimbo da média. Abaixo de 10 não há carimbo.
enum Carimbo {
  muitoBom('Muito bom', 17),
  bom('Bom', 14),
  suficiente('Suficiente', 10);

  const Carimbo(this.texto, this.desde);

  final String texto;

  /// A média mais baixa com este carimbo.
  final int desde;

  static Carimbo? de(int media) {
    for (final carimbo in values) {
      if (media >= carimbo.desde) return carimbo;
    }
    return null;
  }
}

/// A nota de uma disciplina: `certas ÷ respondidas × 20`, arredondada.
class NotaDisciplina {
  const NotaDisciplina({
    required this.disciplina,
    required this.respostas,
    required this.certas,
  });

  /// `mat`, `por`…
  final String disciplina;
  final int respostas;
  final int certas;

  int get nota => (certas / respostas * RegrasBoletim.escala).round();

  bool get positiva => nota >= RegrasBoletim.positiva;

  /// «108 de 120».
  String get textoRespostas => '$certas de $respostas';
}

/// O boletim de um mês.
class Boletim {
  const Boletim({required this.mes, required this.notas});

  /// O boletim do mês de [hoje], ou `null` se nenhuma disciplina chegou às
  /// [RegrasBoletim.minimoRespostas] respostas (o boletim esconde-se).
  static Boletim? de(List<DiaEstudo> dias, {required DateTime hoje}) {
    final contagens = <String, Contagem>{};
    for (final dia in dias) {
      if (dia.dia.year != hoje.year || dia.dia.month != hoje.month) continue;
      for (final MapEntry(:key, :value) in dia.disciplinas.entries) {
        final antes = contagens[key] ?? const Contagem();
        contagens[key] = Contagem(
          respostas: antes.respostas + value.respostas,
          certas: antes.certas + value.certas,
        );
      }
    }
    final notas = [
      for (final MapEntry(:key, :value) in contagens.entries)
        if (value.respostas >= RegrasBoletim.minimoRespostas)
          NotaDisciplina(
            disciplina: key,
            respostas: value.respostas,
            certas: value.certas,
          ),
    ]..sort((a, b) => b.nota.compareTo(a.nota));
    if (notas.isEmpty) return null;
    return Boletim(mes: dayOf(hoje).month, notas: notas);
  }

  /// 1 a 12.
  final int mes;

  /// Da melhor nota para a pior.
  final List<NotaDisciplina> notas;

  /// A média das notas, arredondada.
  int get media =>
      (notas.fold(0, (soma, n) => soma + n.nota) / notas.length).round();

  Carimbo? get carimbo => Carimbo.de(media);

  /// A disciplina com a nota mais baixa: o Dondo sugere-a.
  NotaDisciplina get maisFraca => notas.last;

  /// «Dezembro, de 0 a 20».
  String get subtitulo => '${_meses[mes - 1]}, de 0 a ${RegrasBoletim.escala}';

  static const _meses = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];
}

/// A frase do Dondo para a disciplina mais fraca: «O Português está a
/// pedir ajuda. Vamos?». O artigo e o verbo seguem o nome.
String pedidoDeAjuda(String disciplina, String nome) {
  final (artigo, verbo) = switch (disciplina) {
    'por' || 'ing' => ('O', 'está'),
    'art' || 'jog' => ('Os', 'estão'),
    _ => ('A', 'está'),
  };
  return '$artigo $nome $verbo a pedir ajuda. Vamos?';
}
