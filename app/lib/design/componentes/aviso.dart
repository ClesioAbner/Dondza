import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../letra.dart';
import '../medidas.dart';

/// Uma mensagem curta em baixo do ecrã (uma falha, uma novidade), com as
/// cores do design: fundo verde-noite e texto branco.
void avisarFalha(BuildContext context, String texto) =>
    avisarEm(ScaffoldMessenger.of(context), texto);

/// Como [avisarFalha], quando o ecrã que avisa já saiu (apagar a conta e
/// voltar à Capa): quem chama guarda as [mensagens] antes.
///
/// Com [accao] (Pessoas bloqueadas: «Anular»), o aviso traz esse botão e
/// fica [duracao]; tocar nele faz [onAccao].
void avisarEm(
  ScaffoldMessengerState mensagens,
  String texto, {
  String? accao,
  VoidCallback? onAccao,
  Duration duracao = const Duration(milliseconds: 4000),
}) {
  mensagens
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: mensagens.context.cores.avisoFundo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Raio.botaoCartao),
        ),
        duration: duracao,
        action: accao == null
            ? null
            : SnackBarAction(
                label: accao,
                textColor: CorExtra.gizVerde,
                onPressed: onAccao ?? () {},
              ),
        content: Text(
          texto,
          style: Letra.corpo.copyWith(color: CorExtra.branco),
        ),
      ),
    );
}
