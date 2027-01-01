import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'widgets/campos_conta.dart';
import 'widgets/pagina_conta.dart';

/// Vê o teu e-mail (`3-ver-o-e-mail`): sempre igual, haja conta ou não.
/// «Abrir o e-mail» abre a app de e-mail (sem nenhuma, não aparece) e
/// «Mandar outra vez» só ao fim de 60 segundos.
class EcraVerEmail extends ConsumerWidget {
  const EcraVerEmail({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void entrar() => context.voltarOuIr(Rotas.entrar);
    final temEmail = ref.watch(temAppEmailProvider).value ?? false;
    final texto = LetraConta.texto(context);
    return PaginaConta(
      titulo: 'Vê o teu\ne-mail',
      pose: PoseDondo.le,
      onVoltar: entrar,
      rodape: RodapeConta(
        pergunta: 'Já tens a nova?',
        ligacao: 'Entrar',
        onTap: entrar,
      ),
      corpo: [
        Text.rich(
          TextSpan(
            style: texto,
            children: [
              const TextSpan(text: 'Se houver uma conta com '),
              TextSpan(
                text: email,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: context.cores.texto,
                ),
              ),
              const TextSpan(text: ', o link já está lá.'),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const PassosConta([
          'Abre o e-mail do Dondza.',
          'Toca no link e cria a nova password.',
          'Volta aqui e entra.',
        ]),
        const SizedBox(height: 12),
        Text(
          'Não está lá? Vê também no spam.',
          style: texto.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 14),
        if (temEmail) ...[
          BotaoConta(
            'Abrir o e-mail',
            onTap: () => ref.read(partilhaProvider).abrirAppEmail(),
          ),
          const SizedBox(height: 12),
        ],
        ReenviarConta(
          onMandar: () async {
            try {
              await ref
                  .read(servicoAutenticacaoProvider)
                  .mandarLinkPassword(email);
            } on Object catch (erro) {
              if (context.mounted) {
                avisarFalha(
                  context,
                  (erro is ErroConta
                          ? erro
                          : const ErroConta(FalhaConta.semInternet))
                      .texto,
                );
              }
              rethrow;
            }
          },
        ),
      ],
    );
  }
}
