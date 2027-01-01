/// O `estado.json` do site (`paginas/site/estado.json`): quando volta o
/// serviço, as versões da app e as novidades da versão nova. Lido pela
/// página de manutenção e pela app.
library;

/// Uma linha de «Há um Dondza novo»: «Turmas, Marra com os teus colegas.».
class Novidade {
  const Novidade({required this.titulo, this.texto, this.icone});

  /// `{"titulo", "texto", "icone"}`, ou só o título num texto.
  static Novidade? deJson(Object? json) => switch (json) {
    final String titulo when titulo.trim().isNotEmpty => Novidade(
      titulo: titulo.trim(),
    ),
    {'titulo': final String titulo} when titulo.trim().isNotEmpty => Novidade(
      titulo: titulo.trim(),
      texto: switch (json['texto']) {
        final String texto when texto.trim().isNotEmpty => texto.trim(),
        _ => null,
      },
      icone: switch (json['icone']) {
        final String icone => icone,
        _ => null,
      },
    ),
    _ => null,
  };

  final String titulo;
  final String? texto;

  /// O nome de um ícone de `Icones` («pessoas», «sino»); sem ele, a estrela.
  final String? icone;

  @override
  bool operator ==(Object other) =>
      other is Novidade &&
      other.titulo == titulo &&
      other.texto == texto &&
      other.icone == icone;

  @override
  int get hashCode => Object.hash(titulo, texto, icone);
}

/// O que diz a versão instalada perante o [EstadoServico].
enum SituacaoVersao {
  /// Nada a fazer.
  emDia,

  /// Há uma versão nova: «Mais tarde» cala durante 7 dias.
  nova,

  /// Abaixo da mínima: sem «Mais tarde», a página não fecha.
  obrigatoria,
}

class EstadoServico {
  const EstadoServico({
    this.voltaEm,
    this.minima = 0,
    this.actual = 0,
    this.tamanhoMB,
    this.novidades = const [],
  });

  /// Sem estado lido: tudo normal.
  static const normal = EstadoServico();

  /// Lê o JSON do site; o que estiver mal escrito fica de fora (a app
  /// segue como se nada fosse).
  factory EstadoServico.fromJson(Map<String, Object?> json) {
    final android = json['android'];
    final versoes = android is Map<String, Object?> ? android : const {};
    int numero(Object? valor) => valor is num ? valor.toInt() : 0;
    final tamanho = versoes['tamanhoMB'];
    final novidades = json['novidades'];
    return EstadoServico(
      voltaEm: switch (json['voltaEm']) {
        final String texto => DateTime.tryParse(texto)?.toLocal(),
        _ => null,
      },
      minima: numero(versoes['minima']),
      actual: numero(versoes['actual']),
      tamanhoMB: tamanho is num && tamanho > 0 ? tamanho : null,
      novidades: [
        if (novidades is List)
          for (final n in novidades) ?Novidade.deJson(n),
      ],
    );
  }

  /// Quando volta o serviço; `null`: sem hora («Voltamos já»).
  final DateTime? voltaEm;

  /// O número da versão (o `+número` do pubspec) abaixo do qual a app
  /// não pode continuar, e o da versão mais recente na Play Store.
  final int minima;
  final int actual;

  /// O tamanho da versão nova, se o site o disser.
  final num? tamanhoMB;
  final List<Novidade> novidades;

  /// O que fazer com a versão [instalada]; [caladaAte] é o «Mais tarde».
  SituacaoVersao versao(
    int instalada, {
    required DateTime agora,
    DateTime? caladaAte,
  }) {
    if (instalada < minima) return SituacaoVersao.obrigatoria;
    if (instalada >= actual) return SituacaoVersao.emDia;
    if (caladaAte != null && agora.isBefore(caladaAte)) {
      return SituacaoVersao.emDia;
    }
    return SituacaoVersao.nova;
  }

  /// A hora de [voltaEm] se ainda não passou: «hoje às 14:00», «amanhã às
  /// 09:30»; noutro dia, «a 3 de maio às 14:00». `null` sem hora.
  ({String quando, String hora})? regresso(DateTime agora) {
    final volta = voltaEm;
    if (volta == null || !volta.isAfter(agora)) return null;
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final dia = DateTime(volta.year, volta.month, volta.day);
    final dias = dia.difference(hoje).inDays;
    String doisAlgarismos(int n) => n.toString().padLeft(2, '0');
    return (
      quando: switch (dias) {
        0 => 'hoje',
        1 => 'amanhã',
        _ => 'a ${volta.day}/${doisAlgarismos(volta.month)}',
      },
      hora: '${doisAlgarismos(volta.hour)}:${doisAlgarismos(volta.minute)}',
    );
  }
}
