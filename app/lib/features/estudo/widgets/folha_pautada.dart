import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Uma folha de caderno (`9-escrever`, `10-comparar`): as linhas
/// cinzentas, a margem cor-de-rosa e o texto em cima das linhas. Com
/// [controlador] escreve-se; sem ele mostra [texto].
class FolhaPautada extends StatelessWidget {
  const FolhaPautada({
    super.key,
    this.controlador,
    this.texto = '',
    this.onMudar,
    this.linhas = 9,
    this.entrelinha = 30,
    this.tamanhoLetra = 17,
    this.rotulo,
  });

  final TextEditingController? controlador;
  final String texto;
  final ValueChanged<String>? onMudar;

  /// Quantas linhas tem a folha (cresce com o texto).
  final int linhas;
  final double entrelinha;
  final double tamanhoLetra;

  /// Para o leitor de ecrã («A tua resposta»).
  final String? rotulo;

  static const _margem = 38.0;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
      fontFamily: Letra.familia,
      fontSize: tamanhoLetra,
      fontWeight: FontWeight.w400,
      height: entrelinha / tamanhoLetra,
      color: context.cores.texto,
    );
    final controlador = this.controlador;
    final conteudo = controlador == null
        ? Text(texto, style: estilo)
        : TextField(
            controller: controlador,
            onChanged: onMudar,
            maxLines: null,
            minLines: linhas - 1,
            style: estilo,
            cursorColor: Cor.laranja,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration.collapsed(
              hintText: rotulo,
              hintStyle: estilo.copyWith(color: context.cores.textoSecundario),
            ),
          );
    return Container(
      constraints: BoxConstraints(minHeight: linhas * entrelinha),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(6),
        boxShadow: Sombra.suave,
      ),
      child: CustomPaint(
        painter: _Pauta(cores: context.cores, entrelinha: entrelinha),
        child: Padding(
          // O texto assenta nas linhas: começa meia entrelinha abaixo.
          padding: EdgeInsets.fromLTRB(
            _margem + 10,
            entrelinha * 0.35,
            14,
            entrelinha * 0.65,
          ),
          child: conteudo,
        ),
      ),
    );
  }
}

class _Pauta extends CustomPainter {
  const _Pauta({required this.cores, required this.entrelinha});

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  final double entrelinha;

  @override
  void paint(Canvas canvas, Size size) {
    final linha = Paint()
      ..color = cores.pauta
      ..strokeWidth = 1;
    for (var y = entrelinha; y < size.height; y += entrelinha) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linha);
    }
    canvas.drawLine(
      const Offset(FolhaPautada._margem, 0),
      Offset(FolhaPautada._margem, size.height),
      Paint()
        ..color = cores.margemCaderno
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_Pauta antes) =>
      antes.cores != cores || antes.entrelinha != entrelinha;
}
