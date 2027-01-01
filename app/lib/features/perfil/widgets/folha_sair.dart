import 'package:material_ui/material_ui.dart';

import '../../../core/conta/forma_entrada.dart';
import '../../../design/design.dart';

/// A confirmação de «Terminar sessão». Devolve `true` se a pessoa sair.
///
/// Lembra que o progresso fica na conta e como voltar a entrar
/// ([entrada]), para ninguém sair com medo de perder tudo. Com resultados
/// ainda por enviar ([porEnviar]), avisa que se perdem.
Future<bool?> abrirFolhaSair(
  BuildContext context,
  FormaEntrada? entrada, {
  int porEnviar = 0,
}) {
  final voltar = switch (entrada) {
    FormaEntrada.google || FormaEntrada.facebook =>
      'Para voltar, entra outra vez com ${entrada!.nome}.',
    FormaEntrada.email => 'Para voltar, entra outra vez com o teu email.',
    null => 'Para voltar, entra outra vez como da primeira vez.',
  };
  return abrirFolha<bool>(
    context,
    titulo: 'Terminar sessão?',
    conteudo: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'O teu progresso fica guardado na tua conta. $voltar',
          style: context.letra.apoio,
        ),
        if (porEnviar > 0) ...[
          const SizedBox(height: 12),
          Text(
            porEnviar == 1
                ? 'Tens 1 resultado por enviar: perde-se se saíres sem rede.'
                : 'Tens $porEnviar resultados por enviar: perdem-se se saíres '
                      'sem rede.',
            style: context.letra.apoio.copyWith(
              color: context.cores.laranjaTexto,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 20),
        Botao('Terminar sessão', onTap: () => Navigator.of(context).pop(true)),
        Botao.texto('Cancelar', onTap: () => Navigator.of(context).pop(false)),
        const SizedBox(height: 8),
      ],
    ),
  );
}
