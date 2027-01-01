import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hora atual. Nos testes pode ser substituída para controlar o tempo
/// (vidas que voltam, sequência de dias).
final relogioProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Só a data (sem horas), para comparar dias.
DateTime diaDe(DateTime tempo) => DateTime(tempo.year, tempo.month, tempo.day);

/// Dias de calendário de [de] até [ate] (imune à mudança de hora).
int diasEntre(DateTime de, DateTime ate) {
  final a = DateTime.utc(de.year, de.month, de.day);
  final b = DateTime.utc(ate.year, ate.month, ate.day);
  return b.difference(a).inDays;
}

/// Os meses, com maiúscula («Dezembro»).
const nomesMeses = [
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
