import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/forma_entrada.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../core/conta/ultima_conta.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'entrar_screen.dart';
import 'widgets/campos_conta.dart';
import 'widgets/pagina_conta.dart';
import 'widgets/simbolos_redes.dart';

/// Já usou este telemóvel (`2-ja-usou-este-telemovel`): «Edjo, Ayrton!»,
/// o cartão com a cara e a forma da última vez e um só botão para entrar
/// assim. Se foi com o e-mail, em vez do botão aparece a password.
///
/// «Usar outra conta» esquece esta pessoa e abre Entrar.
class EcraDeNovo extends ConsumerStatefulWidget {
  const EcraDeNovo({super.key});

  @override
  ConsumerState<EcraDeNovo> createState() => _EstadoDeNovo();
}

class _EstadoDeNovo extends ConsumerState<EcraDeNovo> {
  late final UltimaConta? _conta = ref.read(repositorioContaProvider).ultima();
  final _password = TextEditingController();
  var _aEntrar = false;
  var _vistaPassword = false;
  ErroConta? _falha;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _entrar(Future<Sessao?> Function() pedido) async {
    setState(() {
      _aEntrar = true;
      _falha = null;
    });
    final Sessao? sessao;
    try {
      sessao = await pedido();
    } on Object catch (erro) {
      if (mounted) {
        setState(() {
          _aEntrar = false;
          _falha = erro is ErroConta
              ? erro
              : const ErroConta(FalhaConta.semInternet);
        });
      }
      return;
    }
    if (!mounted) return;
    if (sessao == null) {
      setState(() => _aEntrar = false);
      return;
    }
    ref.seguirSessao(context, sessao);
  }

  void _comEmail(String email) {
    setState(() => _vistaPassword = true);
    if (_password.text.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _entrar(
      () => ref
          .read(servicoAutenticacaoProvider)
          .entrarComEmail(email, _password.text),
    );
  }

  Future<void> _outraConta() async {
    await ref.read(repositorioContaProvider).lembrar(null);
    if (mounted) context.pushReplacement(Rotas.entrar);
  }

  @override
  Widget build(BuildContext context) {
    final conta = _conta;
    // Sem ninguém guardado (apagou a conta noutro ecrã): Entrar normal.
    if (conta == null) return const EcraEntrar();
    final falha = _falha;
    final email = conta.forma == FormaEntrada.email ? conta.email : null;

    return PaginaConta(
      titulo: 'Edjo,\n${conta.nome}!',
      pose: PoseDondo.festa,
      altura: PaginaConta.alturaGrande,
      onVoltar: () => context.voltarOuIr(Rotas.capa),
      rodape: RodapeConta(
        pergunta: 'Não és tu?',
        ligacao: 'Usar outra conta',
        onTap: _aEntrar ? null : _outraConta,
      ),
      corpo: [
        _CartaoConta(conta),
        const SizedBox(height: 18),
        if (email != null) ...[
          AutofillGroup(
            child: CampoConta(
              rotulo: 'Password',
              controller: _password,
              tipo: TipoCampo.password,
              erro:
                  falha?.texto ??
                  (_vistaPassword && _password.text.isEmpty
                      ? EcraEntrar.erroPassword
                      : null),
              accao: LigacaoCampo(
                'Esqueci a password',
                onTap: () => context.push(Rotas.esqueciPassword, extra: email),
              ),
              accaoTeclado: TextInputAction.done,
              onChanged: (_) => setState(() => _falha = null),
              onEnviar: () => _comEmail(email),
            ),
          ),
          const SizedBox(height: 24),
          BotaoConta(
            'Entrar',
            aEspera: _aEntrar,
            textoEspera: 'A entrar',
            onTap: () => _comEmail(email),
          ),
        ] else ...[
          BotaoRede(
            texto: 'Continuar com ${conta.forma.nome}',
            simbolo: conta.forma == FormaEntrada.facebook
                ? const SimboloFacebook()
                : const SimboloGoogle(),
            destaque: true,
            aEntrar: _aEntrar,
            onTap: _aEntrar
                ? null
                : () => _entrar(
                    () => ref
                        .read(servicoAutenticacaoProvider)
                        .entrarComRede(
                          conta.forma == FormaEntrada.facebook
                              ? RedeSocial.facebook
                              : RedeSocial.google,
                        ),
                  ),
          ),
          if (falha != null) AvisoConta(falha.texto),
        ],
      ],
    );
  }
}

/// O cartão de quem usou o telemóvel: a cara, o nome e «Da última vez
/// usaste o Google.».
class _CartaoConta extends StatelessWidget {
  const _CartaoConta(this.conta);

  final UltimaConta conta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cores.conta.campo,
        borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        border: Border.all(color: context.cores.contornoBloco, width: 1.5),
      ),
      child: Row(
        children: [
          Avatar(
            id: conta.nome,
            nome: conta.nome,
            escolha: conta.avatar,
            foto: conta.foto,
            tamanho: 60,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conta.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.tituloCartao.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  conta.frase,
                  style: context.letra.corpo.copyWith(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
