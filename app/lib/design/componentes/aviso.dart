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
void avisarEm(ScaffoldMessengerState mensagens, String texto) {
  mensagens
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: mensagens.context.cores.avisoFundo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Raio.botaoCartao),
        ),
        content: Text(
          texto,
          style: Letra.corpo.copyWith(color: CorExtra.branco),
        ),
      ),
    );
}
