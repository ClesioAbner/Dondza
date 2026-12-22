import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/dondo.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/widgets/componentes.dart';
import '../account/acoes_conta.dart';

/// H42 · Perfil: folha que sobe depois da primeira lição e pede para
/// criar um perfil (Google, Facebook, número) ou entrar.
class EcraGuardarPerfil extends ConsumerWidget {
  const EcraGuardarPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xp = ref.watch(progressoProvider.select((p) => p.xp));

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: 'Criar perfil',
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          10,
          24,
          24 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Pega(),
            const SizedBox(height: 14),
            _Intro(xp: xp),
            const SizedBox(height: Espacos.l),
            Botao(
              label: 'Continuar com Google',
              variant: TipoBotao.outlined,
              leading: const IconeMarca(Marca.google),
              onPressed: () => ref.socialSignUp(context, RedeSocial.google),
            ),
            const SizedBox(height: 10),
            Botao(
              label: 'Continuar com Facebook',
              variant: TipoBotao.outlined,
              leading: const IconeMarca(Marca.facebook),
              onPressed: () => ref.socialSignUp(context, RedeSocial.facebook),
            ),
            const SizedBox(height: 10),
            Botao(
              label: 'Usar o número de telemóvel',
              onPressed: () => context.push(Rotas.criarConta),
            ),
            const SizedBox(height: Espacos.xs),
            BotaoLigacao(
              label: 'Já tenho conta',
              onPressed: () => context.push(Rotas.entrar),
            ),
            BotaoLigacao(
              label: 'Agora não, continuar sem guardar',
              style: Tipografia.bodySmall.copyWith(
                color: Cores.onSurfaceVariant,
              ),
              onPressed: () => context.go(Rotas.trilha),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pega de 32 × 4 dp no topo da folha.
class _Pega extends StatelessWidget {
  const _Pega();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 32,
        height: 4,
        decoration: BoxDecoration(
          color: Cores.outline,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// O Dondo de 84 dp, o título e o aviso de que o progresso se perde.
class _Intro extends StatelessWidget {
  const _Intro({required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    final note = Tipografia.body.copyWith(
      fontSize: 14,
      height: 1.45,
      color: Cores.onSurfaceVariant,
    );
    return Row(
      spacing: 12,
      children: [
        const Dondo(PoseDondo.boa, size: 84),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Cria o teu perfil',
                  style: Tipografia.title.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              Text.rich(
                TextSpan(
                  style: note,
                  children: [
                    const TextSpan(text: 'Sem perfil, os '),
                    TextSpan(
                      text: '$xp XP',
                      style: const TextStyle(
                        color: Cores.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const TextSpan(text: ' e a sequência perdem-se. É grátis.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
