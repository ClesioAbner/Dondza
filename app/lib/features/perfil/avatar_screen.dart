import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/perfil.dart';
import '../../design/design.dart';
import 'data/seletor_fotografia.dart';

/// Os avatares, lidos uma vez.
final catalogoAvataresProvider = FutureProvider<CatalogoAvatares>(
  // Já lido (no arranque): fica pronto logo, sem um instante em branco.
  (_) => CatalogoAvatares.lido ?? CatalogoAvatares.preparar(),
  retry: (_, _) => null,
);

/// «O teu avatar» (`1-o-teu-avatar`): uma só página, com tudo à vista. O
/// avatar grande em cima, as 8 peles e os 36 avatares, que descem por baixo
/// de «Guardar». A pessoa só escolhe o avatar e a pele; o cabelo, a roupa e
/// o fundo vêm com cada avatar.
///
/// Tocar num avatar ou numa pele muda logo o de cima. Na lista, cada avatar
/// aparece com a pele dele e o fundo da lista; só o escolhido mostra a pele
/// escolhida. Depois de tocar numa pele, essa fica, mesmo mudando de
/// avatar; antes disso, vale a de cada avatar. Abre na linha do avatar
/// guardado; só se guarda em «Guardar», e sair sem guardar não muda nada.
///
/// Por baixo, «Usar uma fotografia»; na primeira vez em Jogar
/// ([primeiraVez]), «Agora não» no lugar dela.
class EcraAvatar extends ConsumerStatefulWidget {
  const EcraAvatar({super.key, this.primeiraVez = false});

  final bool primeiraVez;

  @override
  ConsumerState<EcraAvatar> createState() => _EstadoAvatar();
}

class _EstadoAvatar extends ConsumerState<EcraAvatar> {
  EscolhaAvatar? _escolha;

  /// Já escolheu uma pele (agora ou numa vez anterior): fica ao mudar de
  /// avatar.
  late var _peleEscolhida = _perfil?.avatar != null;

  late final Perfil? _perfil = ref.read(contaProvider).perfil;

  void _voltar() => context.voltarOuIr(Rotas.perfil);

  void _guardar(EscolhaAvatar escolha) {
    final antiga = _perfil?.fotografia;
    ref.read(contaProvider.notifier).actualizar((p) => p.comAvatar(escolha));
    // Voltar a um avatar apaga a fotografia (no servidor, também).
    if (antiga != null) {
      unawaited(ref.read(seletorFotografiaProvider).apagar(antiga));
    }
    _voltar();
  }

  Future<void> _usarFotografia() async {
    final seletor = ref.read(seletorFotografiaProvider);
    final String? caminho;
    try {
      caminho = await seletor.escolher();
    } on Object {
      if (mounted) {
        avisarFalha(context, 'Não foi possível abrir as fotografias.');
      }
      return;
    }
    if (caminho == null || !mounted) return;
    final antiga = _perfil?.fotografia;
    ref
        .read(contaProvider.notifier)
        .actualizar((p) => p.comFotografia(caminho!));
    if (antiga != null && antiga != caminho) unawaited(seletor.apagar(antiga));
    _voltar();
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = ref.watch(catalogoAvataresProvider);
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra - Topo.recuo,
                8,
                Margem.ecra,
                4,
              ),
              child: Row(
                children: [
                  BotaoIcone(
                    icone: Icones.voltar,
                    rotulo: 'Voltar',
                    onTap: _voltar,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'O teu avatar',
                        style: context.letra.tituloAba.copyWith(fontSize: 28),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (catalogo) {
                AsyncData(:final value) => _escolher(value),
                AsyncError() => ErroCarregar(
                  onTentar: () => ref.invalidate(catalogoAvataresProvider),
                ),
                _ => const _Esqueleto(),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _escolher(CatalogoAvatares catalogo) {
    final primeiro = catalogo.avatares.first;
    final escolha = _escolha ??=
        _perfil?.avatar ??
        EscolhaAvatar(avatar: primeiro.id, pele: primeiro.pele);
    final guardado = _perfil?.avatar?.avatar ?? primeiro.id;

    void escolherAvatar(DesenhoAvatar desenho) => setState(
      () => _escolha = escolha.comAvatar(
        desenho.id,
        pele: _peleEscolhida ? escolha.pele : desenho.pele,
      ),
    );
    void escolherPele(int pele) => setState(() {
      _peleEscolhida = true;
      _escolha = escolha.comPele(pele);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, limites) {
              // Num ecrã baixo, o avatar grande encolhe até metade.
              final grande = (limites.maxHeight * 0.3).clamp(
                _Medidas.grande / 2,
                _Medidas.grande,
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: Semantics(
                      liveRegion: true,
                      label: _descricao(catalogo, escolha),
                      child: ExcludeSemantics(
                        child: ClipOval(
                          child: DesenhoDoAvatar(escolha, tamanho: grande),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Peles(
                    catalogo: catalogo,
                    escolhida: escolha.pele,
                    onEscolher: escolherPele,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _Lista(
                      catalogo: catalogo,
                      escolha: escolha,
                      guardado: guardado,
                      onEscolher: escolherAvatar,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Botao('Guardar', onTap: () => _guardar(escolha)),
              const SizedBox(height: 4),
              widget.primeiraVez
                  ? Botao.texto('Agora não', onTap: _voltar)
                  : Botao.texto('Usar uma fotografia', onTap: _usarFotografia),
            ],
          ),
        ),
      ],
    );
  }

  /// «O teu avatar: Cabelo curto, pele castanha».
  static String _descricao(CatalogoAvatares catalogo, EscolhaAvatar escolha) {
    final desenho = catalogo.desenho(escolha.avatar)?.descricao ?? '';
    final pele = catalogo.peles.elementAtOrNull(escolha.pele)?.descricao;
    return ['O teu avatar: $desenho', ?pele?.toLowerCase()].join(', pele ');
  }
}

/// As medidas do desenho, num ecrã de 393.
abstract final class _Medidas {
  static const grande = 164.0;
  static const porLinha = 4;
  static const entre = 16.0;

  /// O círculo de uma pele, no meio de um toque de 48.
  static const pele = 36.0;
  static const anel = 3.0;
}

/// As 8 peles, pela ordem do ecrã, de ponta a ponta. Cada uma tem 48 de
/// toque; num ecrã estreito, a linha desliza.
class _Peles extends StatelessWidget {
  const _Peles({
    required this.catalogo,
    required this.escolhida,
    required this.onEscolher,
  });

  final CatalogoAvatares catalogo;
  final int escolhida;
  final ValueChanged<int> onEscolher;

  @override
  Widget build(BuildContext context) {
    final peles = catalogo.pelesNoEcra;
    return LayoutBuilder(
      builder: (context, limites) {
        // As oito cabem entre as margens; num telemóvel normal, os alvos de
        // 48 entram um pouco nas margens; se nem assim cabem, a linha rola.
        final lado = math.max(
          Altura.toque,
          (limites.maxWidth - 2 * Margem.ecra) / peles.length,
        );
        final cabe = lado * peles.length <= limites.maxWidth;
        final linha = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, pele) in peles)
              _Opcao(
                lado: lado,
                recuo: (lado - _Medidas.pele) / 2,
                escolhido: i == escolhida,
                rotulo: 'Pele ${pele.descricao.toLowerCase()}',
                onTap: () => onEscolher(i),
                child: ColoredBox(color: pele.pele),
              ),
          ],
        );
        return cabe
            ? Center(child: linha)
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
                child: linha,
              );
      },
    );
  }
}

/// Os 36 avatares, quatro por linha. Só se constroem os que se vêem; abre
/// na linha do [guardado]. O escolhido tem a pele escolhida, o fundo dele
/// e um anel verde (o leitor de ecrã diz «escolhido»).
class _Lista extends StatefulWidget {
  const _Lista({
    required this.catalogo,
    required this.escolha,
    required this.guardado,
    required this.onEscolher,
  });

  final CatalogoAvatares catalogo;
  final EscolhaAvatar escolha;
  final String guardado;
  final ValueChanged<DesenhoAvatar> onEscolher;

  @override
  State<_Lista> createState() => _EstadoLista();
}

class _EstadoLista extends State<_Lista> {
  ScrollController? _deslizar;

  @override
  void dispose() {
    _deslizar?.dispose();
    super.dispose();
  }

  /// O deslocamento que põe a linha do avatar guardado em cima.
  ScrollController _controlador(double altura) => _deslizar ??= () {
    final i = widget.catalogo.avatares.indexWhere(
      (a) => a.id == widget.guardado,
    );
    final linha = i < 0 ? 0 : i ~/ _Medidas.porLinha;
    return ScrollController(initialScrollOffset: linha * altura);
  }();

  @override
  Widget build(BuildContext context) {
    final avatares = widget.catalogo.avatares;
    return LayoutBuilder(
      builder: (context, limites) {
        const margem = Margem.ecra;
        final lado =
            (limites.maxWidth -
                2 * margem -
                _Medidas.entre * (_Medidas.porLinha - 1)) /
            _Medidas.porLinha;
        return GridView.builder(
          controller: _controlador(lado + _Medidas.entre),
          padding: const EdgeInsets.fromLTRB(margem, 8, margem, 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _Medidas.porLinha,
            mainAxisSpacing: _Medidas.entre,
            crossAxisSpacing: _Medidas.entre,
          ),
          itemCount: avatares.length,
          itemBuilder: (context, i) {
            final desenho = avatares[i];
            final escolhido = desenho.id == widget.escolha.avatar;
            return _Opcao(
              lado: lado,
              escolhido: escolhido,
              rotulo: desenho.descricao,
              onTap: () => widget.onEscolher(desenho),
              child: DesenhoDoAvatar(
                escolhido ? widget.escolha : widget.catalogo.naLista(desenho),
                tamanho: lado,
              ),
            );
          },
        );
      },
    );
  }
}

/// Um círculo que se escolhe, a [recuo] da borda. O escolhido tem um anel
/// verde por fora: 3 de folga e 3 de traço.
class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.lado,
    required this.escolhido,
    required this.rotulo,
    required this.onTap,
    required this.child,
    this.recuo = 0,
  });

  final double lado;
  final bool escolhido;
  final String rotulo;
  final VoidCallback onTap;
  final Widget child;

  /// O espaço entre o círculo e a borda do toque.
  final double recuo;

  /// A folga e o traço do anel, por fora do círculo.
  static const _fora = 2 * _Medidas.anel;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      escolhido: escolhido,
      child: SizedBox.square(
        dimension: lado,
        child: Padding(
          padding: EdgeInsets.all(recuo),
          child: Stack(
            fit: StackFit.expand,
            clipBehavior: Clip.none,
            children: [
              ClipOval(child: child),
              if (escolhido)
                Positioned.fill(
                  left: -_fora,
                  top: -_fora,
                  right: -_fora,
                  bottom: -_fora,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: context.cores.verdeCheio,
                        width: _Medidas.anel,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Os avatares a carregar: o avatar grande, as peles, as primeiras linhas
/// de avatares e os botões, nos mesmos sítios, em cinzento.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  static const _peles = 8;
  static const _linhas = 3;

  @override
  Widget build(BuildContext context) {
    return ZonaEsqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra,
                8,
                Margem.ecra,
                8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: Esqueleto.circulo(_Medidas.grande)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: Altura.toque,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < _peles; i++)
                          const Esqueleto.circulo(_Medidas.pele),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, limites) {
                      const entre = _Medidas.entre;
                      const porLinha = _Medidas.porLinha;
                      final lado =
                          (limites.maxWidth - entre * (porLinha - 1)) /
                          porLinha;
                      return Wrap(
                        spacing: entre,
                        runSpacing: entre,
                        children: [
                          for (var i = 0; i < porLinha * _linhas; i++)
                            Esqueleto.circulo(lado),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Esqueleto.botao(),
                SizedBox(height: 4),
                SizedBox(
                  height: Altura.toque,
                  child: Center(child: Esqueleto.linha(largura: 150)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
