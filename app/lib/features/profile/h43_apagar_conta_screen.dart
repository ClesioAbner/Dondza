import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/widgets/componentes.dart';
import 'widgets/caixa_confirmar.dart';

/// H43 · Apagar conta: o aviso, o que é apagado e a confirmação. O botão
/// vermelho só fica ativo depois de marcar «Percebo…».
class EcraApagarConta extends ConsumerStatefulWidget {
  const EcraApagarConta({super.key});

  @override
  ConsumerState<EcraApagarConta> createState() => _EstadoApagarConta();
}

class _EstadoApagarConta extends ConsumerState<EcraApagarConta> {
  bool _understood = false;

  void _delete() {
    ref.read(contaProvider.notifier).signOut();
    context.go(Rotas.contaApagada);
  }

  @override
  Widget build(BuildContext context) {
    final firstName = ref.watch(
      contaProvider.select((a) => a.profile?.firstName),
    );
    void cancel() => context.popOrGo(Rotas.contaSeguranca);
    return EcraFormulario(
      title: 'Apagar conta',
      onBack: cancel,
      footer: Column(
        spacing: 10,
        children: [
          Botao(
            label: 'Apagar a minha conta',
            variant: TipoBotao.danger,
            onPressed: _understood ? _delete : null,
          ),
          Botao(
            label: 'Cancelar',
            variant: TipoBotao.secondary,
            onPressed: cancel,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 16),
        _Aviso(firstName: firstName ?? ''),
        const TituloSeccao(
          'O QUE É APAGADO',
          top: 18,
          color: Cores.onSurfaceVariant,
        ),
        const SizedBox(height: 4),
        const _Item(Icones.trophy, 'Nível, XP, liga e medalhas'),
        const _Item(Icones.clock, 'Estatísticas de todas as categorias'),
        const _Item(Icones.file, 'Batalhas e salas que criaste'),
        const _Item(Icones.chat, 'Amigos e código de amigo'),
        const SizedBox(height: 6),
        LigacaoIcone(
          icon: Icones.download,
          label: 'Descarregar os meus dados primeiro',
          height: 48,
          onPressed: () => showComingSoon(context),
        ),
        const SizedBox(height: 18),
        CaixaConfirmar(
          label: 'Percebo que a conta e os dados são apagados para sempre.',
          value: _understood,
          onChanged: (v) => setState(() => _understood = v),
        ),
      ],
    );
  }
}

/// Cartão `errorContainer`: «Isto não pode ser desfeito» e a frase.
class _Aviso extends StatelessWidget {
  const _Aviso({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Cores.errorContainer,
        borderRadius: BorderRadius.circular(Raios.l),
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 10,
              children: [
                const Icone(
                  Icones.close,
                  size: 20,
                  color: Cores.error,
                  strokeWidth: 2.4,
                ),
                Text(
                  'Isto não pode ser desfeito',
                  style: Tipografia.bodyLarge.copyWith(
                    height: 1.3,
                    color: Cores.onErrorContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Vamos apagar a tua conta, $firstName, e tudo o que está '
              'ligado a ela.',
              style: Tipografia.body.copyWith(
                fontSize: 14,
                height: 1.45,
                color: Cores.onErrorContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma linha de 44 dp da lista «O que é apagado».
class _Item extends StatelessWidget {
  const _Item(this.icon, this.label);

  final Icones icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tamanhos.touchMin,
      child: Row(
        spacing: 12,
        children: [
          Icone(
            icon,
            size: 20,
            color: Cores.onSurfaceVariant,
            strokeWidth: 1.8,
          ),
          Expanded(
            child: Text(label, style: Tipografia.body.copyWith(height: 1.3)),
          ),
        ],
      ),
    );
  }
}
