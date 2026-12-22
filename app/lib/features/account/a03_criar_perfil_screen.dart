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

/// A03 · Criar perfil: Google, Facebook ou o número (A04).
class EcraCriarPerfil extends ConsumerWidget {
  const EcraCriarPerfil({super.key, this.onBack});

  /// Seta «Voltar». Por omissão volta atrás (ou à capa, A06); na aba
  /// Perfil de quem ainda não tem perfil vai para a trilha.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EstruturaBoasVindas(
      pose: PoseDondo.boa,
      title: 'Cria o teu perfil',
      subtitle:
          'Guarda os teus pontos e joga com amigos. É grátis e leva '
          '30 segundos.',
      extra: const _Vantagens(),
      onBack: onBack ?? () => context.popOrGo(Rotas.entrada),
      onGoogle: () => ref.socialSignUp(context, RedeSocial.google),
      onFacebook: () => ref.socialSignUp(context, RedeSocial.facebook),
      phoneLabel: 'Usar o número de telemóvel',
      onPhone: () => context.push(Rotas.criarConta),
      question: 'Já tens perfil?',
      link: 'Entrar',
      onLink: () => context.pushReplacement(Rotas.entrar),
    );
  }
}

/// O que se ganha com perfil: sequência, liga e amigos.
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
