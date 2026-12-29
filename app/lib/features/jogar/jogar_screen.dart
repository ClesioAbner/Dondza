import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../salas/widgets/folha_codigo.dart';
import 'aviso_jogar.dart';
import 'widgets/folha_treino.dart';

/// A aba Jogar (`6-jogar/1-jogar`): a «Batalha rápida» num [CartaoFoco]
/// com um só botão, «Jogar agora», que encontra alguém sem ter de escolher.
/// Por baixo, as outras formas de jogar numa [ListaDondza]: com um amigo,
/// criar ou entrar numa sala, sozinho e as bandeiras.
class EcraJogar extends ConsumerStatefulWidget {
  const EcraJogar({super.key});

  @override
  ConsumerState<EcraJogar> createState() => _EstadoJogar();
}

class _EstadoJogar extends ConsumerState<EcraJogar> {
  /// Quanto tempo o aviso do fim do treino fica à vista.
  static const duracaoAviso = Duration(seconds: 3);

  Timer? _fimAviso;

  @override
  void dispose() {
    _fimAviso?.cancel();
    super.dispose();
  }

  /// «Sozinho»: a folha do treino → o treino. Ao voltar, o aviso «Treino
  /// guardado» (se chegou ao fim) fica uns segundos.
  Future<void> _sozinho() async {
    final pedido = await abrirFolhaTreino(context);
    if (pedido == null || !mounted) return;
    await context.push<void>(
      Rotas.treino(pedido.disciplina, pedido.quantidade),
    );
    if (!mounted || ref.read(avisoJogarProvider) == null) return;
    _fimAviso?.cancel();
    _fimAviso = Timer(duracaoAviso, () {
      if (mounted) ref.read(avisoJogarProvider.notifier).limpar();
    });
  }

  /// «Entrar numa sala»: o código e, se a sala existe, a sala.
  Future<void> _entrarNumaSala() async {
    final sala = await abrirFolhaCodigo(context);
    if (sala != null && mounted) {
      await context.push<void>(Rotas.sala(sala.codigo));
    }
  }

  /// As Dúvidas ainda não têm desenho no fluxo novo.
  void _duvidas() => avisarFalha(context, 'As Dúvidas chegam em breve.');

  @override
  Widget build(BuildContext context) {
    final aviso = ref.watch(avisoJogarProvider);
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Margem.abas, 4, Margem.abas, 24),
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
                    style: Letra.titulo.copyWith(fontSize: 19),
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
                      _entrarNumaSala,
                    ),
                    _modo('Sozinho', 'modo_sozinho.svg', _sozinho),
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
          if (aviso != null)
            Positioned(
              left: Margem.ecra,
              right: Margem.ecra,
              bottom: 12,
              child: AvisoFeito(aviso)
                  .entrar(context, atraso: const Duration(milliseconds: 300)),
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
    const lado = ListaDondza.tamanhoIcone;
    return LinhaLista(
      titulo: nome,
      icone: bandeira
          ? Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Imagem(imagem, largura: lado, altura: lado * 2 / 3),
              ),
            )
          : Imagem(imagem, largura: lado, altura: lado),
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
            style: Letra.tituloCartao.copyWith(fontSize: 17, color: Cor.verde),
          ),
        ),
      ),
    );
  }
}
