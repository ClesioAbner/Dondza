import 'package:material_ui/material_ui.dart';

import '../cores_tema.dart';
import '../letra.dart';
import 'botao.dart';
import 'folha.dart';

/// Uma folha que pergunta antes de sair de alguma coisa a meio
/// (`4-parar-a-meio`, `8-batalha-sair`): o título, a frase, o botão cheio
/// para ficar e, por baixo, o de sair. Devolve `true` só com [sair];
/// [ficar] e fechar a folha deixam tudo como estava.
///
/// Com [sairApaga], o botão de sair é vermelho: sair tem custo (perde-se a
/// batalha).
Future<bool> confirmarNaFolha(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String ficar,
  required String sair,
  bool sairApaga = false,
}) async {
  final saiu = await abrirFolha<bool>(
    context,
    pega: false,
    conteudo: (folha) => _Confirmar(
      titulo: titulo,
      texto: texto,
      ficar: ficar,
      sair: sair,
      sairApaga: sairApaga,
    ),
  );
  return saiu ?? false;
}

class _Confirmar extends StatelessWidget {
  const _Confirmar({
    required this.titulo,
    required this.texto,
    required this.ficar,
    required this.sair,
    required this.sairApaga,
  });

  final String titulo;
  final String texto;
  final String ficar;
  final String sair;
  final bool sairApaga;

  static TextStyle _titulo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -1,
    color: context.cores.texto,
  );

  static TextStyle _texto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: context.cores.textoSecundario,
  );

  @override
  Widget build(BuildContext context) {
    void fechar(bool saiu) => Navigator.of(context).pop(saiu);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(titulo, style: _titulo(context))),
        const SizedBox(height: 10),
        Text(texto, style: _texto(context)),
        const SizedBox(height: 26),
        Botao(ficar, onTap: () => fechar(false)),
        const SizedBox(height: 8),
        if (sairApaga)
          Botao.textoPerigo(sair, onTap: () => fechar(true))
        else
          Botao.texto(sair, onTap: () => fechar(true)),
        const SizedBox(height: 8),
      ],
    );
  }
}
