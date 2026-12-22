import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../controlador_partida.dart';
import '../domain/partida.dart';

/// Os ecrãs da batalha (K03, K04, K08, K05) só existem com uma partida a
/// decorrer. Sem ela (ex.: a app voltou do fundo), regressa à lista K01.
class ComPartida extends ConsumerWidget {
  const ComPartida({super.key, required this.builder});

  final Widget Function(Partida match) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final match = ref.watch(partidaProvider);
    if (match != null) return builder(match);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go(Rotas.batalhas);
    });
    return const Scaffold();
  }
}
