import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/telemovel.dart';
import '../../core/widgets/componentes.dart';
import 'widgets/com_resumo.dart';

/// E27 · Conta e segurança: formas de entrar, os dados, a sessão atual,
/// terminar sessão (A06) e apagar a conta (H43).
class EcraContaSeguranca extends ConsumerWidget {
  const EcraContaSeguranca({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ComResumo(
      builder: (context, profile, data) => EcraFormulario(
        title: 'Conta e segurança',
        onBack: () => context.popOrGo(Rotas.definicoes),
        children: [
          const TituloSeccao('FORMAS DE ENTRAR', top: 14),
          _FormaEntrar(
            leading: const IconeMarca(Marca.google),
            title: 'Google',
            linked: profile.email,
          ),
          const _FormaEntrar(
            leading: IconeMarca(Marca.facebook),
            title: 'Facebook',
            linked: null,
          ),
          _FormaEntrar(
            leading: const Icone(
              Icones.phone,
              size: 18,
              color: Cores.primaryDark,
              strokeWidth: 1.9,
            ),
            title: 'Telemóvel',
            linked: switch (profile.phone) {
              final phone? => Telemovel.masked(phone),
              null => null,
            },
            linkedLabel: 'Verificado',
          ),
          const TituloSeccao('OS TEUS DADOS'),
          LinhaLista(
            leading: const CaixaIcone(icon: Icones.download),
            title: 'Descarregar os meus dados',
            subtitle: 'Pontos, medalhas e histórico',
            onTap: () => showComingSoon(context),
          ),
          LinhaLista(
            leading: const CaixaIcone(icon: Icones.users),
            title: 'Encarregado de educação',
            subtitle: 'Resumo semanal por SMS, opcional',
            onTap: () => showComingSoon(context),
          ),
          const TituloSeccao('SESSÕES'),
          LinhaLista(
            leading: const CaixaIcone(icon: Icones.device),
            title: 'Este telemóvel',
            subtitle: data.device,
          ),
          const SizedBox(height: 8),
          LigacaoIcone(
            icon: Icones.logout,
            label: 'Terminar sessão',
            height: 52,
            onPressed: () {
              ref.read(contaProvider.notifier).signOut();
              context.go(Rotas.entrada);
            },
          ),
          LigacaoIcone(
            icon: Icones.close,
            label: 'Apagar conta',
            color: Cores.error,
            onPressed: () => context.push(Rotas.apagarConta),
          ),
        ],
      ),
    );
  }
}

/// Uma forma de entrar: ligada mostra o detalhe ([linked]) e um selo;
/// por ligar mostra «Não ligado» e o botão «Ligar».
class _FormaEntrar extends StatelessWidget {
  const _FormaEntrar({
    required this.leading,
    required this.title,
    required this.linked,
    this.linkedLabel = 'Ligado',
  });

  final Widget leading;
  final String title;
  final String? linked;
  final String linkedLabel;

  @override
  Widget build(BuildContext context) {
    final linked = this.linked;
    return LinhaLista(
      leading: CaixaIcone(child: leading),
      title: title,
      subtitle: linked ?? 'Não ligado',
      trailing: linked != null
          ? Selo(linkedLabel)
          : _BotaoLigar(
              label: 'Ligar $title',
              onPressed: () => showComingSoon(context),
            ),
    );
  }
}

/// «Ligar»: pílula de 32 dp com contorno `outlineVariant` (alvo de 44 dp).
class _BotaoLigar extends StatelessWidget {
  const _BotaoLigar({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        height: Tamanhos.touchMin,
        child: Center(
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Cores.outlineVariant),
            ),
            alignment: Alignment.center,
            child: Text(
              'Ligar',
              style: Tipografia.bodySmall.copyWith(
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: Cores.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
