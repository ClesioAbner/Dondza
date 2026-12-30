import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// «Queres parar aqui?» (`4-parar-a-meio`), com o × ou o botão voltar a
/// meio da Marra. `true` com «Parar por agora»; «Continuar a marrar» e
/// fechar a folha ficam na pergunta.
Future<bool> perguntarParar(BuildContext context, {required int continua}) {
  return confirmarNaFolha(
    context,
    titulo: 'Queres parar aqui?',
    texto:
        'Guardamos o que já fizeste. Quando voltares, continuas na '
        'pergunta $continua.',
    ficar: 'Continuar a marrar',
    sair: 'Parar por agora',
  );
}
