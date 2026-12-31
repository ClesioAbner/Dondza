import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'acoes_pessoa.dart';
import 'controlador_duelo.dart';
import 'data/repositorio_amigos.dart';
import 'domain/amigo.dart';
import 'widgets/avatar_jogador.dart';

/// Desafia um amigo (`6-jogar/5-desafia-um-amigo`): os amigos em cima
/// (quem te ganhou da última vez primeiro), o resumo da última batalha e
/// três frases para escolher, todas do ficheiro: nunca texto livre, porque
/// há menores na app. «Enviar desafio» manda a notificação e, como o amigo
/// não precisa de estar ligado, começas logo as tuas 10 perguntas.
/// Carregar demoradamente num amigo abre as opções dele. Sem amigos, só
/// «Convidar».
class EcraDesafiarAmigo extends ConsumerStatefulWidget {
  const EcraDesafiarAmigo({super.key, this.para});

  /// O amigo já escolhido («Desafiar» nas opções de uma pessoa).
  final String? para;

  @override
  ConsumerState<EcraDesafiarAmigo> createState() => _EstadoDesafiar();
}

class _EstadoDesafiar extends ConsumerState<EcraDesafiarAmigo> {
  late String? _escolhido = widget.para;
  var _frase = 0;
  var _aEnviar = false;

  void _voltar() => context.voltarOuIr(Rotas.jogar);

  Future<void> _convidar() async {
    try {
      await ref.read(partilhaProvider).partilhar(Partilha.convite);
    } on Object {
      if (mounted) avisarFalha(context, 'Não foi possível partilhar.');
    }
  }

  void _escolher(Amigo amigo) => setState(() {
    _escolhido = amigo.jogador.id;
    _frase = 0;
  });

  Future<void> _opcoes(Amigo amigo) async {
    final accao = await opcoesDaPessoa(
      context,
      ref,
      amigo.jogador,
      amigos: true,
    );
    if (accao == AccaoPessoa.desafiar && mounted) _escolher(amigo);
  }

  /// Manda o desafio e começa as tuas 10 perguntas.
  Future<void> _enviar(Amigo amigo, String frase) async {
    setState(() => _aEnviar = true);
    try {
      final desafio = await ref
          .read(repositorioAmigosProvider)
          .desafiar(amigo, frase);
      final pronto = await ref
          .read(controladorDueloProvider.notifier)
          .comecarDesafio(desafio);
      if (!mounted) return;
      if (pronto) {
        avisarFalha(context, 'Desafio enviado a ${amigo.jogador.nome}.');
        context.go(Rotas.duelo);
      } else {
        setState(() => _aEnviar = false);
      }
    } on Object {
      if (mounted) {
        setState(() => _aEnviar = false);
        avisarFalha(context, 'Sem internet. Tenta outra vez.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final amigos = ref.watch(amigosProvider);
    final frases = ref.watch(frasesDesafioProvider);
    final lista = amigos.value;
    final textos = frases.value;

    final Widget corpo;
    Widget? rodape;
    var aCarregar = false;
    if (amigos.hasError || frases.hasError) {
      corpo = ErroCarregar(
        onTentar: () => ref
          ..invalidate(amigosProvider)
          ..invalidate(frasesDesafioProvider),
      );
    } else if (lista == null || textos == null) {
      aCarregar = true;
      corpo = _Esqueleto(onConvidar: _convidar);
      rodape = const Esqueleto.botao();
    } else if (lista.isEmpty) {
      corpo = const _SemAmigos();
      rodape = Botao('Convidar', onTap: _convidar);
    } else {
      final amigo = lista.firstWhere(
        (a) => a.jogador.id == _escolhido,
        orElse: () => lista.first,
      );
      final opcoes = textos.de(amigo.grupo);
      final frase = opcoes[_frase.clamp(0, opcoes.length - 1)];
      corpo = _Escolhas(
        amigos: lista,
        escolhido: amigo,
        frases: opcoes,
        frase: _frase,
        onAmigo: _escolher,
        onOpcoes: _opcoes,
        onFrase: (i) => setState(() => _frase = i),
        onConvidar: _convidar,
      );
      rodape = Botao(
        'Enviar desafio',
        onTap: _aEnviar ? null : () => _enviar(amigo, frase),
      );
    }

    final ecra = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Topo(
            titulo: 'Desafia um amigo',
            grande: true,
            onVoltar: _voltar,
          ),
        ),
        Expanded(child: corpo),
        if (rodape != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
            child: rodape,
          ),
      ],
    );
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(child: aCarregar ? ZonaEsqueleto(child: ecra) : ecra),
    );
  }
}

/// Os amigos, o resumo da última batalha e as três frases.
class _Escolhas extends StatelessWidget {
  const _Escolhas({
    required this.amigos,
    required this.escolhido,
    required this.frases,
    required this.frase,
    required this.onAmigo,
    required this.onOpcoes,
    required this.onFrase,
    required this.onConvidar,
  });

  final List<Amigo> amigos;
  final Amigo escolhido;
  final List<String> frases;
  final int frase;
  final ValueChanged<Amigo> onAmigo;
  final ValueChanged<Amigo> onOpcoes;
  final ValueChanged<int> onFrase;
  final VoidCallback onConvidar;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FilaAmigos(
            amigos: amigos,
            escolhido: escolhido,
            onEscolher: onAmigo,
            onOpcoes: onOpcoes,
            onConvidar: onConvidar,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 34),
                Text(
                  escolhido.resumo,
                  style: context.letra.corpo.copyWith(
                    fontSize: 17,
                    color: context.cores.textoSecundario,
                  ),
                ),
                const SizedBox(height: 22),
                const _TituloFrases(),
                const SizedBox(height: 12),
                ListaEscolha(
                  opcoes: [for (final f in frases) LinhaEscolha(f)],
                  escolhida: frase,
                  onEscolher: onFrase,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Os amigos e as frases a carregar: a fila de pessoas, o resumo e as
/// três frases em cinzento; «Convidar» e o título ficam.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto({required this.onConvidar});

  final VoidCallback onConvidar;

  /// As pessoas que se vêem na fila.
  static const _pessoas = 4;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 12, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _FilaAmigos.alturaDe(context),
            child: Row(
              children: [
                const SizedBox(width: _FilaAmigos._margem),
                for (var i = 0; i < _pessoas; i++)
                  const SizedBox(
                    width: _FilaAmigos._largura,
                    child: Column(
                      children: [
                        SizedBox.square(
                          dimension: _FilaAmigos._anel,
                          child: Center(
                            child: Esqueleto.circulo(_FilaAmigos._foto),
                          ),
                        ),
                        SizedBox(height: 8),
                        Esqueleto.linha(largura: 46, altura: 12),
                      ],
                    ),
                  ),
                _Convidar(onTap: onConvidar),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Margem.abas),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 36),
                Esqueleto.linha(largura: 190),
                SizedBox(height: 26),
                _TituloFrases(),
                SizedBox(height: 12),
                EsqueletoLista(
                  linhas: 3,
                  icone: false,
                  seta: false,
                  marca: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «O que lhe dizes?», por cima das frases.
class _TituloFrases extends StatelessWidget {
  const _TituloFrases();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        'O que lhe dizes?',
        style: context.letra.titulo.copyWith(fontSize: 22),
      ),
    );
  }
}

/// Os amigos numa fila que desliza, de ponta a ponta do ecrã, e
/// «Convidar» no fim. Cinco cabem sem deslizar; com mais, o último fica
/// cortado a meio, para se perceber que há mais.
class _FilaAmigos extends StatelessWidget {
  const _FilaAmigos({
    required this.amigos,
    required this.escolhido,
    required this.onEscolher,
    required this.onOpcoes,
    required this.onConvidar,
  });

  final List<Amigo> amigos;
  final Amigo escolhido;
  final ValueChanged<Amigo> onEscolher;
  final ValueChanged<Amigo> onOpcoes;
  final VoidCallback onConvidar;

  /// O avatar e o anel verde de quem está escolhido (3 de folga e 3 de
  /// traço).
  static const _foto = 58.0;
  static const _anel = 70.0;

  /// A largura de cada pessoa e a margem até à primeira.
  static const _largura = 74.0;
  static const _margem = 15.0;

  /// 96 com a letra normal; o nome (16) pode crescer.
  static double alturaDe(BuildContext context) {
    final aMais = MediaQuery.textScalerOf(context).scale(16) - 16;
    return 96 + aMais * 1.4;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alturaDe(context),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: _margem),
        children: [
          for (final amigo in amigos)
            _Pessoa(
              nome: amigo.jogador.nome,
              escolhido: amigo == escolhido,
              onTap: () => onEscolher(amigo),
              onLongPress: () => onOpcoes(amigo),
              foto: AvatarJogador(amigo.jogador, tamanho: _foto),
            ),
          _Convidar(onTap: onConvidar),
        ],
      ),
    );
  }
}

/// «Convidar», o último da fila: o + num círculo com contorno.
class _Convidar extends StatelessWidget {
  const _Convidar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Pessoa(
      nome: 'Convidar',
      escolhido: false,
      onTap: onTap,
      foto: Container(
        width: _FilaAmigos._foto,
        height: _FilaAmigos._foto,
        decoration: BoxDecoration(
          color: context.cores.cartao,
          shape: BoxShape.circle,
          border: Border.all(color: context.cores.contorno, width: 1.5),
        ),
        child: Center(
          child: Icone(Icones.mais, cor: context.cores.verde, tamanho: 26),
        ),
      ),
    );
  }
}

class _Pessoa extends StatelessWidget {
  const _Pessoa({
    required this.nome,
    required this.escolhido,
    required this.onTap,
    required this.foto,
    this.onLongPress,
  });

  final String nome;
  final bool escolhido;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget foto;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      onLongPress: onLongPress,
      rotulo: nome,
      escolhido: escolhido,
      child: SizedBox(
        width: _FilaAmigos._largura,
        child: Column(
          children: [
            Container(
              width: _FilaAmigos._anel,
              height: _FilaAmigos._anel,
              alignment: Alignment.center,
              decoration: escolhido
                  ? BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: context.cores.verde, width: 3),
                    )
                  : null,
              child: foto,
            ),
            const SizedBox(height: 4),
            Text(
              nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.letra.botao.copyWith(
                fontSize: 16,
                fontWeight: escolhido ? FontWeight.w800 : FontWeight.w700,
                color: context.cores.texto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sem amigos: o Dondo a acenar e o convite.
class _SemAmigos extends StatelessWidget {
  const _SemAmigos();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: Margem.ecra),
        child: Column(
          children: [
            DondoReaccao(EstadoDondo.recebe, tamanho: 200),
            SizedBox(height: 18),
            TituloEcra('Ainda não tens amigos aqui', centrado: true),
            SizedBox(height: 8),
            SubtituloEcra(
              'Convida a tua turma para jogar contigo.',
              centrado: true,
            ),
          ],
        ),
      ),
    );
  }
}
