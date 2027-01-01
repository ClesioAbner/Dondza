import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/relogio.dart';
import 'controlador_registo.dart';
import 'domain/registo_estudo.dart';

/// As horas a que a pessoa marra (`GET /eu/horas`, «Quando mais marras»).
/// Até haver servidor, conta-se no registo deste telemóvel.
@immutable
class HorasDeEstudo {
  const HorasDeEstudo({required this.porHora, required this.diasDeUso});

  /// Os últimos dias que contam.
  static const dias = 30;

  /// Com menos dias de uso, ainda não se mostra o gráfico
  /// (`2-lembretes-conta-nova`).
  static const diasParaMostrar = 7;

  /// As horas do gráfico: das 6 às 22.
  static const primeira = 6;
  static const ultima = 22;

  /// Quantas respostas em cada hora, de 0 a 23.
  final List<int> porHora;

  /// Em quantos dias respondeu.
  final int diasDeUso;

  bool get temDados => diasDeUso >= diasParaMostrar;

  /// A hora em que mais marra (a barra laranja); `null` sem respostas.
  int? get maisUsada {
    var melhor = -1;
    var maximo = 0;
    for (var h = 0; h < porHora.length; h++) {
      if (porHora[h] > maximo) (melhor, maximo) = (h, porHora[h]);
    }
    return melhor < 0 ? null : melhor;
  }

  factory HorasDeEstudo.de(Iterable<DiaEstudo> dias) {
    final porHora = List.filled(24, 0);
    var diasDeUso = 0;
    for (final dia in dias) {
      if (dia.respostas > 0) diasDeUso++;
      for (final MapEntry(:key, :value) in dia.horas.entries) {
        if (key >= 0 && key < 24) porHora[key] += value;
      }
    }
    return HorasDeEstudo(porHora: porHora, diasDeUso: diasDeUso);
  }
}

/// Os dias do registo nos últimos [HorasDeEstudo.dias].
Iterable<DiaEstudo> _recentes(Ref ref) {
  final hoje = diaDe(ref.watch(relogioProvider)());
  return ref
      .watch(registoProvider)
      .where((d) => diasEntre(d.dia, hoje) < HorasDeEstudo.dias);
}

final horasDeEstudoProvider = Provider<HorasDeEstudo>(
  (ref) => HorasDeEstudo.de(_recentes(ref)),
);

/// Os segundos de cada pergunta: a média da pessoa nos últimos 30 dias;
/// sem dados, 35.
final segundosPorPerguntaProvider = Provider<int>((ref) {
  var segundos = 0;
  var respostas = 0;
  for (final dia in _recentes(ref)) {
    if (dia.segundos <= 0) continue;
    segundos += dia.segundos;
    respostas += dia.respostas;
  }
  return respostas == 0
      ? ControladorRegisto.segundosPorOmissao
      : (segundos / respostas).round();
});
