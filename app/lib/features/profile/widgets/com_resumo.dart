import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/account/controlador_conta.dart';
import '../../../core/account/perfil.dart';
import '../../../core/widgets/componentes.dart';
import '../data/repositorio_perfil.dart';
import '../domain/resumo_perfil.dart';

/// Espera pelo perfil e pelo [ResumoPerfil] e só então constrói o ecrã.
/// Enquanto carrega (ou se a conta acabou de sair) mostra o indicador.
class ComResumo extends ConsumerWidget {
  const ComResumo({super.key, required this.builder});

  final Widget Function(BuildContext context, Perfil profile, ResumoPerfil data)
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(contaProvider.select((a) => a.profile));
    final data = ref.watch(resumoPerfilProvider).value;
    if (profile == null || data == null) {
      return const Scaffold(body: Center(child: IndicadorCarga()));
    }
    return builder(context, profile, data);
  }
}
