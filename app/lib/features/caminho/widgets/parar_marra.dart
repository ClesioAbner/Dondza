import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// «Queres parar aqui?» (`4-parar-a-meio`), com o × ou o botão voltar a
/// meio da Marra. `true` com «Parar por agora»; «Continuar a marrar» e
/// fechar a folha ficam na pergunta.
Future<bool> perguntarParar(
  BuildContext context, {
  required int continua,
}) async {
  final parar = await abrirFolha<bool>(
    context,
    pega: false,
    conteudo: (folha) => _PararAqui(continua: continua),
  );
  return parar ?? false;
}

class _PararAqui extends StatelessWidget {
  const _PararAqui({required this.continua});

  /// A pergunta onde continua quando voltar.
  final int continua;

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -1,
    color: Cor.texto,
  );

  static const _texto = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: Cor.textoSecundario,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: const Text('Queres parar aqui?', style: _titulo),
        ),
        const SizedBox(height: 10),
        Text(
          'Guardamos o que já fizeste. Quando voltares, continuas na '
          'pergunta $continua.',
          style: _texto,
        ),
        const SizedBox(height: 26),
        Botao(
          'Continuar a marrar',
          onTap: () => Navigator.of(context).pop(false),
        ),
        const SizedBox(height: 8),
        Botao.texto(
          'Parar por agora',
          onTap: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
