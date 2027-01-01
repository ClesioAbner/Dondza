import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/email.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'criar_conta_screen.dart';
import 'widgets/campos_conta.dart';
import 'widgets/pagina_conta.dart';

/// Confirmar o e-mail (`4-confirmar-o-e-mail`), aberto pelo cartão do
/// Início. Não impede nada: é para a pessoa poder recuperar a conta.
///
/// «Mudar» pede a password outra vez e manda o link para o e-mail novo
/// (`verifyBeforeUpdateEmail`): o endereço só muda quando ela o confirmar.
/// Ao voltar à app, vê se já confirmou; se sim, o cartão desaparece.
class EcraConfirmarEmail extends ConsumerStatefulWidget {
  const EcraConfirmarEmail({super.key});

  static const confirmado = 'E-mail confirmado. Obrigado!';
  static const mandado = 'Mandámos outra vez. Vê o teu e-mail.';

  @override
  ConsumerState<EcraConfirmarEmail> createState() => _EstadoConfirmar();
}

class _EstadoConfirmar extends ConsumerState<EcraConfirmarEmail> {
  late final _email = TextEditingController(
    text: ref.read(contaProvider).perfil?.email ?? '',
  );
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: _verSeConfirmou);
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _verSeConfirmou() async {
    final confirmou = await ref.verSeConfirmou();
    if (!confirmou || !mounted) return;
    final mensagens = ScaffoldMessenger.of(context);
    context.voltarOuIr(Rotas.inicio);
    avisarEm(mensagens, EcraConfirmarEmail.confirmado);
  }

  Future<void> _mudar() async {
    final novo = await abrirFolha<String>(
      context,
      titulo: 'Mudar o e-mail',
      conteudo: (_) => const _FolhaMudarEmail(),
    );
    if (novo != null && mounted) {
      avisarFalha(
        context,
        'Mandámos um link para $novo. O e-mail muda quando o confirmares.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final temEmail = ref.watch(temAppEmailProvider).value ?? false;
    return PaginaConta(
      titulo: 'Confirma o\nteu e-mail',
      pose: PoseDondo.le,
      onVoltar: () => context.voltarOuIr(Rotas.inicio),
      corpo: [
        Text(
          'Se um dia esqueceres a password, é por aqui que recuperas a conta.',
          style: LetraConta.texto(context),
        ),
        const SizedBox(height: 20),
        CampoConta(
          rotulo: 'E-mail',
          controller: _email,
          tipo: TipoCampo.email,
          soLeitura: true,
          accao: LigacaoCampo('Mudar', onTap: _mudar),
        ),
        const SizedBox(height: 20),
        const PassosConta(['Abre o e-mail do Dondza.', 'Toca em «Confirmar».']),
        const SizedBox(height: 24),
        if (temEmail) ...[
          BotaoConta(
            'Abrir o e-mail',
            onTap: () => ref.read(partilhaProvider).abrirAppEmail(),
          ),
          const SizedBox(height: 12),
        ],
        ReenviarConta(
          comecarAEsperar: false,
          onMandar: () async {
            try {
              await ref.read(servicoAutenticacaoProvider).mandarConfirmacao();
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
            if (context.mounted) {
              avisarFalha(context, EcraConfirmarEmail.mandado);
            }
          },
        ),
      ],
    );
  }
}

/// A folha de «Mudar»: o e-mail novo e a password. Devolve o e-mail novo
/// quando o link foi mandado.
class _FolhaMudarEmail extends ConsumerStatefulWidget {
  const _FolhaMudarEmail();

  @override
  ConsumerState<_FolhaMudarEmail> createState() => _EstadoFolhaMudar();
}

class _EstadoFolhaMudar extends ConsumerState<_FolhaMudarEmail> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _tentou = false;
  var _aMandar = false;
  ErroConta? _falha;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _mandar() async {
    setState(() => _tentou = true);
    if (!Email.valido(_email.text) || _password.text.isEmpty) return;
    final novo = Email.limpo(_email.text);
    setState(() {
      _aMandar = true;
      _falha = null;
    });
    try {
      await ref
          .read(servicoAutenticacaoProvider)
          .mudarEmail(novo: novo, password: _password.text);
    } on Object catch (erro) {
      if (mounted) {
        setState(() {
          _aMandar = false;
          _falha = erro is ErroConta
              ? erro
              : const ErroConta(FalhaConta.semInternet);
        });
      }
      return;
    }
    if (mounted) context.pop(novo);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CampoConta(
              rotulo: 'E-mail novo',
              controller: _email,
              tipo: TipoCampo.email,
              autofocus: true,
              erro: _tentou && !Email.valido(_email.text)
                  ? EcraCriarConta.erroEmail
                  : null,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            CampoConta(
              rotulo: 'Password',
              controller: _password,
              tipo: TipoCampo.password,
              erro:
                  _falha?.texto ??
                  (_tentou && _password.text.isEmpty
                      ? 'Escreve a password.'
                      : null),
              accaoTeclado: TextInputAction.done,
              onChanged: (_) => setState(() => _falha = null),
              onEnviar: _mandar,
            ),
            const SizedBox(height: 24),
            BotaoConta(
              'Mandar o link',
              aEspera: _aMandar,
              textoEspera: 'A mandar',
              onTap: _mandar,
            ),
          ],
        ),
      ),
    );
  }
}
