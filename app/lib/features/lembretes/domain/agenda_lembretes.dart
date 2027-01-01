/// Os avisos que o telemóvel mostra (`4-no-ecra-bloqueado`): os próximos
/// sete dias escolhidos, à hora escolhida. Quem avisa é o telemóvel, sem
/// internet; a conta refaz-se ao acabar um quiz e ao abrir ou fechar a app,
/// por isso quem deixa de abrir a app deixa de receber ao fim de sete.
library;

import 'package:flutter/foundation.dart';

import '../../../core/conta/lembretes.dart';

/// Um aviso marcado no telemóvel.
@immutable
class AvisoMarcado {
  const AvisoMarcado({
    required this.quando,
    required this.titulo,
    required this.texto,
  });

  /// A hora local: depois de mudar o fuso, o telemóvel volta a marcar à
  /// mesma hora do relógio.
  final DateTime quando;

  /// «Edjo, faltam 4 perguntas».
  final String titulo;

  /// «Com 4 fechas o teu dia em Matemática. São uns 3 minutos.»
  final String texto;

  Map<String, Object?> toJson() => {
    'ano': quando.year,
    'mes': quando.month,
    'dia': quando.day,
    'hora': quando.hour,
    'minuto': quando.minute,
    'titulo': titulo,
    'texto': texto,
  };

  @override
  bool operator ==(Object other) =>
      other is AvisoMarcado &&
      other.quando == quando &&
      other.titulo == titulo &&
      other.texto == texto;

  @override
  int get hashCode => Object.hash(quando, titulo, texto);

  @override
  String toString() => 'AvisoMarcado($quando, $titulo)';
}

/// O que conta para escrever os avisos.
typedef SituacaoDia = ({
  /// O primeiro nome («Edjo»).
  String nome,

  /// A meta diária, em perguntas.
  int meta,

  /// As perguntas já respondidas hoje.
  int feitasHoje,

  /// A disciplina em que marrou por último («Matemática»), se houver.
  String? disciplina,

  /// Os segundos de cada pergunta (a média da pessoa, ou 35).
  int segundosPorPergunta,
});

abstract final class AgendaLembretes {
  /// Quantos avisos ficam marcados de cada vez.
  static const quantos = 7;

  /// Os próximos [quantos] avisos a partir de [agora]. Com a meta de hoje
  /// feita, hoje não há aviso; sem nenhum dia escolhido, não há nenhum.
  static List<AvisoMarcado> proximos(
    Lembretes lembretes,
    SituacaoDia situacao, {
    required DateTime agora,
  }) {
    if (!lembretes.activo) return const [];
    final avisos = <AvisoMarcado>[];
    // Duas semanas chegam para achar sete dias, mesmo com um dia só.
    for (var i = 0; avisos.length < quantos && i < 7 * quantos; i++) {
      final dia = DateTime(agora.year, agora.month, agora.day + i);
      if (!lembretes.dias.contains(dia.weekday)) continue;
      final quando = DateTime(
        dia.year,
        dia.month,
        dia.day,
        lembretes.hora,
        lembretes.minuto,
      );
      if (!quando.isAfter(agora)) continue;
      final hoje = i == 0;
      if (hoje && situacao.feitasHoje >= situacao.meta) continue;
      avisos.add(
        hoje ? deHoje(quando, situacao) : _deOutroDia(quando, situacao),
      );
    }
    return avisos;
  }

  /// «Edjo, faltam 4 perguntas» / «Com 4 fechas o teu dia em Matemática.
  /// São uns 3 minutos.» Sem [minutos], só a primeira frase (a prévia do
  /// `1-depois-do-primeiro-passo`).
  static AvisoMarcado deHoje(
    DateTime quando,
    SituacaoDia s, {
    bool minutos = true,
  }) {
    final faltam = s.meta - s.feitasHoje;
    final duracao = (faltam * s.segundosPorPergunta / 60).ceil();
    final onde = s.disciplina == null ? '' : ' em ${s.disciplina}';
    return AvisoMarcado(
      quando: quando,
      titulo:
          '${s.nome}, ${faltam == 1 ? 'falta 1 pergunta' : 'faltam $faltam perguntas'}',
      texto: [
        'Com $faltam fechas o teu dia$onde.',
        if (minutos)
          duracao <= 1 ? 'É um minuto.' : 'São uns $duracao minutos.',
      ].join(' '),
    );
  }

  /// «Edjo, vamos marrar?» / «São 10 perguntas.»
  static AvisoMarcado _deOutroDia(DateTime quando, SituacaoDia s) =>
      AvisoMarcado(
        quando: quando,
        titulo: '${s.nome}, vamos marrar?',
        texto: 'São ${s.meta} perguntas.',
      );
}
