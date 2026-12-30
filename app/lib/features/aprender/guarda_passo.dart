import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../caminho/controlador_caminho.dart';
import 'data/repositorio_aulas.dart';

/// Para os ecrãs de um passo (Percebe, Experimenta): um passo fechado não
/// abre, nem por link nem pelo botão voltar. Vai para o caminho logo a
/// seguir ao primeiro frame.
mixin GuardaPasso<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// O id curto da disciplina (`mat`).
  String get disciplina;
  NivelTrilha get nivel;

  /// O passo, de 0 a 4 (o passo 1 é o 0).
  int get no;

  /// O passo, para [aulaDoPassoProvider].
  QualPasso get qual => (id: disciplina, nivel: nivel, numero: no + 1);

  /// Se o passo está aberto (o actual, ou um já feito).
  late final bool aberto = ref
      .read(caminhoProvider(disciplina))
      .podeJogar(nivel, no + 1);

  var _aSair = false;

  @override
  void initState() {
    super.initState();
    if (!aberto) irParaCaminho();
  }

  /// Sai para o caminho (passo fechado, ou ainda por escrever). Chamar
  /// várias vezes sai só uma.
  void irParaCaminho() {
    if (_aSair) return;
    _aSair = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(Rotas.caminho(disciplina));
    });
  }
}
