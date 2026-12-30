import 'jogador.dart';

/// Um desafio entre dois amigos (`6-jogar/5-desafia-um-amigo`).
///
/// Não é preciso estarem os dois ligados: se não estiverem, cada um joga
/// as mesmas 10 perguntas quando puder, com os mesmos 15 segundos. O
/// resultado sai quando os dois acabarem; ao fim de [RegrasDesafio.espera]
/// sem resposta, o desafio acaba e não conta para ninguém.
class Desafio {
  const Desafio({
    required this.id,
    required this.amigo,
    required this.frase,
    required this.prazo,
    this.ligado = false,
    this.amigoJogou = false,
  });

  final String id;

  /// O outro: a quem mandaste ou quem te mandou.
  final Jogador amigo;

  /// Uma das frases prontas (nunca texto livre).
  final String frase;

  /// Até quando o desafio espera.
  final DateTime prazo;

  /// O amigo está ligado agora: a batalha é ao mesmo tempo, como a rápida.
  final bool ligado;

  /// O amigo já jogou as 10 (um desafio recebido): as certas dele chegam
  /// a cada resposta tua.
  final bool amigoJogou;
}

abstract final class RegrasDesafio {
  /// Quanto tempo um desafio espera pelo outro.
  static const espera = Duration(hours: 24);

  /// «hoje às 18:40», «amanhã às 18:40» ou «dia 3 às 18:40».
  static String prazo(DateTime prazo, DateTime agora) {
    final hora =
        '${prazo.hour.toString().padLeft(2, '0')}:'
        '${prazo.minute.toString().padLeft(2, '0')}';
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final dia = DateTime(prazo.year, prazo.month, prazo.day);
    return switch (dia.difference(hoje).inDays) {
      0 => 'hoje às $hora',
      1 => 'amanhã às $hora',
      _ => 'dia ${prazo.day} às $hora',
    };
  }
}
