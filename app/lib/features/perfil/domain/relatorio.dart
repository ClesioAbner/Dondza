/// O Relatório do dia (`3-relatorio-do-dia`, `GET /eu/dias/{dia}`): quanto
/// falta para a meta, as certas e as falhadas, cada disciplina e o passo
/// para amanhã. Até haver servidor, as contas vêm do registo do dia.
library;

import '../../../core/conta/lembretes.dart';
import '../../../core/por_extenso.dart';
import '../../progresso/domain/registo_estudo.dart';

/// O nome e a imagem de uma disciplina, do catálogo.
typedef InfoDisciplina = ({String nome, String imagem});

/// Uma disciplina do dia: «Matemática, 5 certas em 5».
class LinhaRelatorio {
  const LinhaRelatorio({
    required this.nome,
    required this.imagem,
    required this.certas,
    required this.respostas,
  });

  final String nome;

  /// Ficheiro em `assets/img/`.
  final String imagem;
  final int certas;
  final int respostas;

  int get falhadas => respostas - certas;

  /// «5 certas em 5», «1 certa em 3».
  String get texto =>
      '$certas ${certas == 1 ? 'certa' : 'certas'} em $respostas';
}

/// O passo de amanhã: onde falhou mais hoje.
class PassoAmanha {
  const PassoAmanha({required this.assunto, required this.falhadas});

  /// «Há ou à?».
  final String assunto;
  final int falhadas;

  /// «Falhaste duas perguntas neste passo.»
  String get texto =>
      'Falhaste ${numeroPorExtenso(falhadas, feminino: true)} '
      '${falhadas == 1 ? 'pergunta' : 'perguntas'} neste passo.';
}

class RelatorioDia {
  const RelatorioDia({
    required this.dia,
    required this.meta,
    required this.respostas,
    required this.certas,
    required this.minutos,
    required this.linhas,
    this.amanha,
    this.disciplinaAmanha,
  });

  /// O relatório de [hoje] a partir do registo do [dia] (`null`: ainda não
  /// respondeu). As disciplinas fora de [catalogo] ficam de fora; o
  /// [assuntoDe] dá o nome de um passo do caminho.
  factory RelatorioDia.de(
    DiaEstudo? dia, {
    required DateTime hoje,
    required int meta,
    required Map<String, InfoDisciplina> catalogo,
    required String? Function(ChavePasso passo) assuntoDe,
  }) {
    final linhas = [
      for (final MapEntry(:key, :value) in (dia?.disciplinas ?? {}).entries)
        if (catalogo[key] case final info?)
          LinhaRelatorio(
            nome: info.nome,
            imagem: info.imagem,
            certas: value.certas,
            respostas: value.respostas,
          ),
    ]..sort((a, b) => b.respostas.compareTo(a.respostas));

    // O passo com mais falhadas (o mais recente, se empatar).
    MapEntry<String, Contagem>? pior;
    for (final passo in (dia?.passos ?? {}).entries) {
      if (passo.value.falhadas == 0) continue;
      if (pior == null || passo.value.falhadas >= pior.value.falhadas) {
        pior = passo;
      }
    }
    final chave = pior == null ? null : ChavePasso(pior.key);
    final assunto = chave == null ? null : assuntoDe(chave);

    return RelatorioDia(
      dia: hoje,
      meta: meta,
      respostas: dia?.respostas ?? 0,
      certas: dia?.certas ?? 0,
      minutos: ((dia?.segundos ?? 0) / 60).ceil(),
      linhas: linhas,
      amanha: assunto == null
          ? null
          : PassoAmanha(assunto: assunto, falhadas: pior!.value.falhadas),
      disciplinaAmanha: chave?.disciplina,
    );
  }

  final DateTime dia;
  final int meta;
  final int respostas;
  final int certas;
  final int minutos;
  final List<LinhaRelatorio> linhas;

  /// O passo onde falhou mais; `null` sem falhas.
  final PassoAmanha? amanha;

  /// A disciplina desse passo (para onde vai «Fazer as que faltam»).
  final String? disciplinaAmanha;

  int get falhadas => respostas - certas;
  int get faltam => (meta - respostas).clamp(0, meta);
  bool get metaFeita => respostas >= meta;
  bool get semRespostas => respostas == 0;

  /// «quarta».
  String get diaSemana => Lembretes.nomesDias[dia.weekday - 1];

  /// «Faltam 2 para a meta», «Meta feita», «Hoje ainda não marraste.».
  String get titulo => switch (this) {
    RelatorioDia(semRespostas: true) => 'Hoje ainda não marraste.',
    RelatorioDia(metaFeita: true) => 'Meta feita',
    _ => faltam == 1 ? 'Falta 1 para a meta' : 'Faltam $faltam para a meta',
  };

  /// «8 de 10, em 7 minutos».
  String get resumo =>
      '$respostas de $meta'
      '${minutos > 0 ? ', em $minutos ${minutos == 1 ? 'minuto' : 'minutos'}' : ''}';

  /// O conselho para amanhã: o passo onde falhou mais, ou «Hoje acertaste
  /// tudo…».
  String? get conselho => switch ((semRespostas, amanha)) {
    (true, _) => null,
    (_, final PassoAmanha passo) =>
      'Começa por «${passo.assunto}». ${passo.texto}',
    _ => 'Hoje acertaste tudo. Segue para o próximo passo.',
  };
}
