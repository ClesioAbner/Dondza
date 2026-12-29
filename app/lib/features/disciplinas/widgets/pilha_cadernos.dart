import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/caderno.dart';

/// Os cadernos uns por cima dos outros, cada um com o seu desvio.
class PilhaCadernos extends StatelessWidget {
  const PilhaCadernos({
    super.key,
    required this.cadernos,
    required this.onAbrir,
    this.comecar = false,
  });

  final List<Caderno> cadernos;
  final ValueChanged<Caderno> onAbrir;

  /// No Início: cadernos maiores e os por começar dizem «Começar», a
  /// verde. Nas Disciplinas, nada.
  final bool comecar;

  /// O `--d` dos HTML: 30 ms entre cadernos.
  static Duration _atraso(int i) => Duration(milliseconds: 30 * i);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, caderno) in cadernos.indexed) ...[
          if (i > 0) const SizedBox(height: CartaoCaderno.intervalo),
          CartaoCaderno(
            nome: caderno.nome,
            imagem: caderno.disciplina.capa,
            estado: caderno.comecado
                ? caderno.textoLicao
                : (comecar ? 'Começar' : null),
            desvio: CartaoCaderno.desvioDe(i),
            tamanho: comecar ? TamanhoCaderno.inicio : TamanhoCaderno.pilha,
            destaque: comecar && !caderno.comecado,
            onTap: () => onAbrir(caderno),
          ).entrar(context, atraso: _atraso(i)),
        ],
      ],
    );
  }
}
