import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/regras_conta.dart';
import '../../core/conta/servico_autenticacao.dart';
import 'acoes_conta.dart';
import 'criar_conta_screen.dart';
import 'widgets/campos_conta.dart';
import 'widgets/pagina_conta.dart';

/// Como te chamas? (`1-se-faltar-o-nome`): quando o Google ou o Facebook
/// não dão o nome. «Começar a marrar» cria a conta e abre o Início. De 2 a
/// 40 letras, com acentos e apóstrofo.
class EcraNome extends ConsumerStatefulWidget {
  const EcraNome({super.key});

  @override
  ConsumerState<EcraNome> createState() => _EstadoNome();
}

class _EstadoNome extends ConsumerState<EcraNome> {
  final _nome = TextEditingController();
  var _tentou = false;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _continuar() {
    setState(() => _tentou = true);
    if (!RegrasConta.nomeValido(_nome.text)) return;
    final sessao = ref.read(sessaoSemNomeProvider);
    if (sessao == null) {
      context.go(Rotas.capa);
      return;
    }
    ref.criarConta(context, sessao, _nome.text);
  }

  /// Voltar sai da sessão: sem nome, a conta não fica criada.
  void _voltar() {
    ref.read(sessaoSemNomeProvider.notifier).guardar(null);
    ref.read(servicoAutenticacaoProvider).sair().ignore();
    context.go(Rotas.capa);
  }

  @override
  Widget build(BuildContext context) {
    return PaginaConta(
      titulo: 'Como te chamas?',
      compacta: true,
      onVoltar: _voltar,
      corpo: [
        Text(
          'É o nome que os teus colegas vão ver.',
          style: LetraConta.texto(context),
        ),
        const SizedBox(height: 18),
        CampoConta(
          rotulo: 'Nome',
          controller: _nome,
          tipo: TipoCampo.nome,
          autofocus: true,
          erro: _tentou && !RegrasConta.nomeValido(_nome.text)
              ? EcraCriarConta.erroNome
              : null,
          accaoTeclado: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onEnviar: _continuar,
        ),
        const SizedBox(height: 24),
        BotaoConta('Começar a marrar', onTap: _continuar),
      ],
    );
  }
}
