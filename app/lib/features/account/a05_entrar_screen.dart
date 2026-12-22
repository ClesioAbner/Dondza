import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/dondo.dart';
import 'acoes_conta.dart';
import 'widgets/estrutura_boas_vindas.dart';

/// A05 · Entrar: Google, Facebook ou o número de telemóvel.
class EcraEntrar extends ConsumerWidget {
  const EcraEntrar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EstruturaBoasVindas(
      pose: PoseDondo.ola,
      title: 'Bem-vindo de volta',
      subtitle: 'Entra para continuar a tua sequência, os pontos e a liga.',
      onBack: () => context.popOrGo(Rotas.entrada),
      onGoogle: () => ref.socialSignIn(context, RedeSocial.google),
      onFacebook: () => ref.socialSignIn(context, RedeSocial.facebook),
      phoneLabel: 'Continuar com o número',
      onPhone: () => context.push(Rotas.entrarNumero),
      question: 'Ainda não tens perfil?',
      link: 'Criar perfil',
      onLink: () => context.pushReplacement(Rotas.criarPerfil),
    );
  }
}
