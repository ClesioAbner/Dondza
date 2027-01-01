import '../../../core/relogio.dart';
import 'jogador.dart';

/// Uma pessoa bloqueada e desde quando (Pessoas bloqueadas).
class Bloqueada {
  const Bloqueada(this.pessoa, {required this.desde});

  final Jogador pessoa;
  final DateTime desde;

  /// «Hoje», «Ontem», «Há 18 dias»; com mais de um mês, «Desde 3 de maio».
  String quando(DateTime agora) {
    final dias = diaDe(agora).difference(diaDe(desde)).inDays;
    return switch (dias) {
      <= 0 => 'Hoje',
      1 => 'Ontem',
      <= 31 => 'Há $dias dias',
      _ => 'Desde ${desde.day} de ${nomesMeses[desde.month - 1]}',
    };
  }

  @override
  bool operator ==(Object other) =>
      other is Bloqueada && other.pessoa == pessoa && other.desde == desde;

  @override
  int get hashCode => Object.hash(pessoa, desde);
}
