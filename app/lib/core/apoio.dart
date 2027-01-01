/// O contacto do apoio da Dondza («Ajuda» no Perfil, «Pedir uma cópia dos
/// meus dados»).
abstract final class Apoio {
  /// Por preencher: o dono da app ainda não deu o endereço. O teste de
  /// produção (`test/legal/por_preencher_test.dart`) falha enquanto houver
  /// `[` aqui ou nos textos legais.
  static const email = '[E-MAIL DE APOIO]';

  /// O assunto da mensagem de «Ajuda».
  static const assuntoAjuda = 'Ajuda com o Dondza';

  /// Em quantos dias o apoio responde («Escreve-nos»). Por preencher.
  static const diasResposta = '[2]';
}

/// Prazos e pedidos sobre os dados da pessoa (Privacidade e termos,
/// Apagar a conta). Os números são os dos textos legais.
abstract final class PedidosDados {
  /// Em quantos dias se apaga a conta. Por preencher, como nos textos.
  static const diasParaApagar = '[30]';

  /// Em quantos dias chega o ficheiro com a cópia. Por preencher.
  static const diasParaCopia = '[2]';

  /// O assunto do e-mail de «Pedir uma cópia dos meus dados».
  static const assuntoCopia = 'Pedido de cópia dos meus dados';

  /// O e-mail já escrito; o apoio responde para o endereço de quem pede.
  static String textoCopia(String? email) =>
      'Olá. Peço uma cópia dos meus dados do Dondza'
      '${email == null ? '' : ', da conta $email'}. Obrigado.';
}
