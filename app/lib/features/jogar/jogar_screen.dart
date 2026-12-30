import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/definicoes/repositorio_definicoes.dart';
import '../../design/design.dart';
import 'data/repositorio_amigos.dart';
import 'domain/desafio.dart';

/// A aba Jogar (`6-jogar/1-jogar`): a «Batalha rápida» num [CartaoFoco]
/// com um só botão, «Jogar agora», que encontra alguém sem ter de escolher.
/// Por baixo, as outras formas de jogar numa [ListaDondza]: com um amigo,
/// criar ou entrar numa sala, sozinho e as bandeiras. Um desafio por
/// responder abre por cima (`5-desafio-recebido`), uma vez.
class EcraJogar extends ConsumerStatefulWidget {
  const EcraJogar({super.key});

  @override
  ConsumerState<EcraJogar> createState() => _EstadoJogar();
}

class _EstadoJogar extends ConsumerState<EcraJogar> {
  /// As Dúvidas ainda não têm desenho no fluxo novo.
  void _duvidas() => avisarFalha(context, 'As Dúvidas chegam em breve.');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pedirAvatar());
  }

  /// Na primeira vez em Jogar, quem ainda não tem cara ([Perfil.temCara]) vê
  /// o ecrã de o escolher, com «Agora não». Só uma vez.
  void _pedirAvatar() {
    if (!mounted) return;
    final perfil = ref.read(contaProvider).perfil;
    final definicoes = ref.read(definicoesProvider.notifier);
    if (perfil == null || ref.read(definicoesProvider).avatarPedido) return;
    definicoes.actualizar((d) => d.copyWith(avatarPedido: true));
    if (perfil.temCara) return;
    context.push(Rotas.avatarPrimeiraVez);
  }

  /// O primeiro desafio por responder que ainda não se abriu.
  void _abrirDesafio(List<Desafio>? recebidos) {
    final vistos = ref.read(desafiosVistosProvider);
    final desafio = recebidos?.where((d) => !vistos.contains(d.id)).firstOrNull;
    if (desafio == null) return;
    ref.read(desafiosVistosProvider.notifier).ver(desafio.id);
    context.push(Rotas.desafioRecebido(desafio.id));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      desafiosRecebidosProvider,
      (_, recebidos) => _abrirDesafio(recebidos.value),
    );
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              Margem.abas,
              4,
              Margem.abas,
              MenuDondza.espacoFim(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: TituloAba('Jogar')),
                    _Ligacao('Tirar dúvidas', onTap: _duvidas),
                  ],
                ),
                const SizedBox(height: 18),
                CartaoFoco(
                  titulo: 'Batalha rápida',
                  texto: '10 perguntas contra alguém do teu nível.',
                  botao: 'Jogar agora',
                  onTap: () => context.push(Rotas.procurar()),
                ).entrar(context),
                const SizedBox(height: 26),
                Semantics(
                  header: true,
                  child: Text(
                    'Outras formas de jogar',
                    style: context.letra.titulo.copyWith(fontSize: 19),
                  ),
                ),
                const SizedBox(height: 10),
                ListaDondza(
                  alturaLinha: 62,
                  linhas: [
                    _modo(
                      'Com um amigo',
                      'modo_amigo.png',
                      () => context.push(Rotas.amigo),
                    ),
                    _modo(
                      'Criar uma sala',
                      'modo_sala.svg',
                      () => context.push(Rotas.criarSala),
                    ),
                    _modo(
                      'Entrar numa sala',
                      'modo_entrar.svg',
                      () => context.push(Rotas.entrarSala),
                    ),
                    _modo(
                      'Sozinho',
                      'modo_sozinho.svg',
                      () => context.push(Rotas.sozinho),
                    ),
                    _modo(
                      'Bandeiras',
                      'fl_mz.svg',
                      () => context.push(Rotas.bandeiras),
                      bandeira: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Uma linha da lista, com a imagem do modo (a bandeira mais baixa, com
  /// os cantos redondos).
  static LinhaLista _modo(
    String nome,
    String imagem,
    VoidCallback onTap, {
    bool bandeira = false,
  }) {
    return LinhaLista(
      titulo: nome,
      icone: IconeModo(imagem, bandeira: bandeira),
      onTap: onTap,
    );
  }
}

/// Uma ligação verde no topo («Tirar dúvidas»), com 48 de alvo.
class _Ligacao extends StatelessWidget {
  const _Ligacao(this.texto, {required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Altura.toque),
        child: Center(
          widthFactor: 1,
          child: Text(
            texto,
            style: context.letra.tituloCartao.copyWith(
              fontSize: 17,
              color: context.cores.verde,
            ),
          ),
        ),
      ),
    );
  }
}
