import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/estudo.dart';

/// «No teu documento, página 3» e o pedaço da página onde está a resposta,
/// com o que importa sublinhado a laranja (`7-certa`, `8-errada`,
/// `10-comparar`). É o texto exacto do documento.
class ExcertoDoDocumento extends StatelessWidget {
  const ExcertoDoDocumento(this.excerto, {super.key});

  final ExcertoDocumento excerto;

  static TextStyle _titulo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    color: context.cores.texto,
  );

  static TextStyle _texto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 15.5,
    fontWeight: FontWeight.w400,
    height: 1.55,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(excerto.titulo, style: _titulo(context)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          decoration: BoxDecoration(
            color: context.cores.cartao,
            borderRadius: BorderRadius.circular(6),
            boxShadow: Sombra.suave,
          ),
          child: Text.rich(
            TextSpan(children: partesSublinhadas(excerto)),
            style: _texto(context),
          ),
        ),
      ],
    );
  }
}

/// O texto do [excerto] em pedaços, com os destaques a negrito sobre o
/// laranja claro (o leitor de ecrã lê o texto seguido).
List<TextSpan> partesSublinhadas(ExcertoDocumento excerto) {
  final texto = excerto.texto;
  final minusculas = texto.toLowerCase();
  // Onde começa e acaba cada destaque, sem se sobreporem.
  final zonas = <(int, int)>[];
  for (final destaque in excerto.destaques) {
    final i = minusculas.indexOf(destaque.toLowerCase());
    if (i < 0) continue;
    final fim = i + destaque.length;
    if (zonas.any((z) => i < z.$2 && fim > z.$1)) continue;
    zonas.add((i, fim));
  }
  zonas.sort((a, b) => a.$1.compareTo(b.$1));
  const marca = TextStyle(
    fontWeight: FontWeight.w800,
    backgroundColor: CorExtra.fitaCola,
  );
  final partes = <TextSpan>[];
  var desde = 0;
  for (final (inicio, fim) in zonas) {
    if (inicio > desde) {
      partes.add(TextSpan(text: texto.substring(desde, inicio)));
    }
    partes.add(TextSpan(text: texto.substring(inicio, fim), style: marca));
    desde = fim;
  }
  if (desde < texto.length) partes.add(TextSpan(text: texto.substring(desde)));
  return partes;
}
