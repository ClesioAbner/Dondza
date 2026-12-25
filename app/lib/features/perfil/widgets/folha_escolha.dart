import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Abre uma folha com [opcoes] em grelha de [colunas] e «Guardar»; devolve
/// a escolhida, ou `null` se fechou sem guardar. Usada nas Definições para
/// a meta diária e a hora do lembrete (o fluxo não as desenha: seguem a
/// folha da classe).
Future<int?> abrirFolhaEscolha(
  BuildContext context, {
  required String titulo,
  required List<int> opcoes,
  required int atual,
  required String Function(int) texto,
  int colunas = 4,
}) {
  return abrirFolha<int>(
    context,
    titulo: titulo,
    conteudo: (_) =>
        _Escolha(opcoes: opcoes, atual: atual, texto: texto, colunas: colunas),
  );
}

class _Escolha extends StatefulWidget {
  const _Escolha({
    required this.opcoes,
    required this.atual,
    required this.texto,
    required this.colunas,
  });

  final List<int> opcoes;
  final int atual;
  final String Function(int) texto;
  final int colunas;

  @override
  State<_Escolha> createState() => _EstadoEscolha();
}

class _EstadoEscolha extends State<_Escolha> {
  late int _escolhida = widget.atual;

  static const _espaco = 8.0;

  @override
  Widget build(BuildContext context) {
    final linhas = [
      for (var i = 0; i < widget.opcoes.length; i += widget.colunas)
        widget.opcoes.skip(i).take(widget.colunas).toList(),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        for (final (i, linha) in linhas.indexed) ...[
          if (i > 0) const SizedBox(height: _espaco),
          Row(
            children: [
              for (var j = 0; j < widget.colunas; j++) ...[
                if (j > 0) const SizedBox(width: _espaco),
                Expanded(
                  child: j < linha.length
                      ? BotaoEscolha(
                          widget.texto(linha[j]),
                          escolhido: linha[j] == _escolhida,
                          onTap: () => setState(() => _escolhida = linha[j]),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: 16),
        Botao(
          'Guardar',
          relevo: true,
          onTap: () => Navigator.of(context).pop(_escolhida),
        ),
      ],
    );
  }
}
