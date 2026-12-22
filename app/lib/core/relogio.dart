import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hora atual. Nos testes pode ser substituída para controlar o tempo
/// (vidas que voltam, sequência de dias).
final relogioProvider = Provider<DateTime Function()>((_) => DateTime.now);

/// Só a data (sem horas), para comparar dias.
DateTime dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

/// Dias de calendário de [from] até [to] (imune à mudança de hora).
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}
