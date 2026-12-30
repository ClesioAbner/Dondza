import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Mostra o [child] sempre com o tema claro, mesmo com a app no escuro.
///
/// Para o que fica por cima de uma fotografia clara (a capa da Volta ao
/// mundo): as letras e os botões do escuro não se leriam nela.
class SempreClaro extends StatelessWidget {
  const SempreClaro({super.key, required this.child});

  final Widget child;

  /// Feito uma vez: o tema não muda.
  static final _tema = temaDondza();

  @override
  Widget build(BuildContext context) => Theme(data: _tema, child: child);
}
