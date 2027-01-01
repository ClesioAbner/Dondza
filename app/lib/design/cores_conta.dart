import 'package:flutter/widgets.dart';

/// As cores das páginas de entrar e de criar conta (`autenticacao-dondza`),
/// no claro e no escuro. Um ecrã lê-as com `context.cores.conta`.
///
/// A faixa verde de cima e os símbolos do Google e do Facebook não mudam
/// com o tema.
class CoresConta {
  const CoresConta._({
    required this.folha,
    required this.campo,
    required this.contorno,
    required this.activo,
    required this.erro,
    required this.botao,
    required this.ligacao,
    required this.divisor,
    required this.passoFundo,
    required this.passoTexto,
  });

  /// A faixa de cima, com a seta, o título e o Dondo.
  static const faixa = Color(0xFF245C3F);

  /// A folha arredondada por baixo da faixa.
  final Color folha;

  /// O fundo dos campos e dos botões do Google e do Facebook.
  final Color campo;

  /// O contorno normal, o do campo onde se escreve e o do campo com erro.
  final Color contorno;
  final Color activo;
  final Color erro;

  /// O botão cheio («Entrar», «Criar conta»).
  final Color botao;

  /// «Esqueci a password», «Criar conta», «Mudar».
  final Color ligacao;

  /// A linha de «ou» e dos passos.
  final Color divisor;

  /// Os círculos com os números dos passos («Abre o e-mail do Dondza.»).
  final Color passoFundo;
  final Color passoTexto;

  static const claro = CoresConta._(
    folha: Color(0xFFF7F9F6),
    campo: Color(0xFFFFFFFF),
    contorno: Color(0xFFC9D3CA),
    activo: Color(0xFF336A4C),
    erro: Color(0xFFB3261E),
    botao: Color(0xFF336A4C),
    ligacao: Color(0xFF245C3F),
    divisor: Color(0xFFDCE3DD),
    passoFundo: Color(0xFFDDEDE2),
    passoTexto: Color(0xFF245C3F),
  );

  static const escuro = CoresConta._(
    folha: Color(0xFF111412),
    campo: Color(0xFF1B1F1C),
    contorno: Color(0xFF3B433D),
    activo: Color(0xFF7CC79E),
    erro: Color(0xFFFF8A80),
    botao: Color(0xFF2F7A55),
    ligacao: Color(0xFF7CC79E),
    divisor: Color(0xFF2A302C),
    passoFundo: Color(0xFF282E2A),
    passoTexto: Color(0xFF7CC79E),
  );
}
