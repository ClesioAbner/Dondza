import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../controlador_ronda.dart';
import '../domain/ronda.dart';

/// Manda a escolha para correcção. Pode falhar (sem rede): avisa, e
/// «Verificar» continua activo para tentar outra vez.
Future<void> verificarComAviso(
  BuildContext context,
  ControladorRonda controlador,
) async {
  try {
    await controlador.verificar();
  } on Object {
    if (context.mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
  }
}

/// O estado de cada opção para o desenho: escolhida antes de verificar;
/// certa e errada depois.
extension EstadoNaRonda on Ronda {
  EstadoOpcao estadoDe(int opcao) {
    final correcao = this.correcao;
    if (correcao == null) {
      return opcao == escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
    }
    if (opcao == correcao.indiceCerto) return EstadoOpcao.certa;
    if (opcao == correcao.escolhida) return EstadoOpcao.errada;
    return EstadoOpcao.normal;
  }
}
