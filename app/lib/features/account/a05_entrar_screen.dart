import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/dondo.dart';
import '../../core/widgets/componentes.dart';
import 'acoes_conta.dart';
import 'widgets/estrutura_boas_vindas.dart';

/// A05 · Entrar: o único caminho para entrar ou criar conta.
///
/// Google, Facebook ou o número (A07 → código A08). Quem já tem conta
/// entra logo na trilha; quem é novo escolhe o nome (A04) e a meta (A09).
class EcraEntrar extends ConsumerWidget {
  const EcraEntrar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EstruturaBoasVindas(
      pose: PoseDondo.ola,
      title: 'Bem-vindo ao Dondza',
      subtitle: 'Entra ou cria a tua conta. É grátis e leva 30 segundos.',
      extra: const _Vantagens(),
      onBack: () => context.popOrGo(Rotas.entrada),
      onGoogle: () => ref.socialSignIn(context, RedeSocial.google),
      onFacebook: () => ref.socialSignIn(context, RedeSocial.facebook),
      phoneLabel: 'Continuar com o número',
      onPhone: () => context.push(Rotas.entrarNumero),
    );
  }
}

/// O que se ganha com conta: sequência, liga e amigos.
class _Vantagens extends StatelessWidget {
  const _Vantagens();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Etiqueta(label: 'Sequência', icon: Icones.flame),
        Etiqueta(label: 'Liga', icon: Icones.award),
        Etiqueta(label: 'Amigos', icon: Icones.users),
      ],
    );
  }
}
