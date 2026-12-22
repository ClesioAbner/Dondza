import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../account/a03_criar_perfil_screen.dart';
import 'e21_perfil_screen.dart';

/// Aba Perfil: o E21 para quem tem perfil; para o convidado, o A03
/// (criar perfil), com a seta a voltar à trilha.
class AbaPerfil extends ConsumerWidget {
  const AbaPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guest = ref.watch(contaProvider.select((a) => a.isGuest));
    if (!guest) return const EcraPerfil();
    return EcraCriarPerfil(onBack: () => context.go(Rotas.trilha));
  }
}
