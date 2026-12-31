import 'dart:async';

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

/// «O teu avatar» (`6-escolher-avatar`): o avatar grande em cima, os 12
/// desenhos, a pele (aplica-se aos 12) e o fundo. Tocar muda logo o de
/// cima; só se guarda em «Guardar», e sair sem guardar não muda nada.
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
    final escolha = _escolha ??=
        _perfil?.avatar ?? EscolhaAvatar(avatar: catalogo.avatares.first.id);
    void mudar(EscolhaAvatar nova) => setState(() => _escolha = nova);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Semantics(
                    liveRegion: true,
                    label:
                        'O teu avatar: '
                        '${catalogo.desenho(escolha.avatar)?.descricao ?? ''}',
                    child: ExcludeSemantics(
                      child: ClipOval(
                        child: DesenhoDoAvatar(escolha, tamanho: 128),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _Grelha(
                  catalogo: catalogo,
                  escolha: escolha,
                  onEscolher: mudar,
                ),
                const SizedBox(height: 22),
                _LinhaCores(
                  rotulo: 'Pele',
                  cores: [for (final p in catalogo.peles) p.pele],
                  escolhida: escolha.pele,
                  nome: (i) =>
                      'Tom de pele ${i + 1} de ${catalogo.peles.length}',
                  onEscolher: (i) => mudar(escolha.copyWith(pele: i)),
                ),
                const SizedBox(height: 8),
                _LinhaCores(
                  rotulo: 'Fundo',
                  cores: catalogo.fundos,
                  escolhida: escolha.fundo,
                  nome: (i) => 'Fundo ${i + 1} de ${catalogo.fundos.length}',
                  onEscolher: (i) => mudar(escolha.copyWith(fundo: i)),
                ),
              ],
            ),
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
}

/// Os 12 avatares, quatro por linha, com a pele escolhida. O escolhido tem
/// o fundo escolhido e um anel verde (o estado não fica só na cor: o leitor
/// de ecrã diz «escolhido»).
class _Grelha extends StatelessWidget {
  const _Grelha({
    required this.catalogo,
    required this.escolha,
    required this.onEscolher,
  });

  final CatalogoAvatares catalogo;
  final EscolhaAvatar escolha;
  final ValueChanged<EscolhaAvatar> onEscolher;

  /// Os que não estão escolhidos têm o fundo cinzento-verde.
  static const _fundoNeutro = 3;
  static const _porLinha = 4;
  static const _entre = 12.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final lado = (limites.maxWidth - _entre * (_porLinha - 1)) / _porLinha;
        return Wrap(
          spacing: _entre,
          runSpacing: _entre,
          children: [
            for (final desenho in catalogo.avatares)
              _Opcao(
                lado: lado,
                escolhido: desenho.id == escolha.avatar,
                rotulo: desenho.descricao,
                onTap: () => onEscolher(escolha.copyWith(avatar: desenho.id)),
                child: DesenhoDoAvatar(
                  EscolhaAvatar(
                    avatar: desenho.id,
                    pele: escolha.pele,
                    fundo: desenho.id == escolha.avatar
                        ? escolha.fundo
                        : _fundoNeutro,
                  ),
                  tamanho: lado,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Um círculo que se escolhe. Os outros ficam a [recuo] da borda; o
/// escolhido encolhe para dentro de um anel verde de 3, com 3 de folga.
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

  /// O espaço à volta do círculo quando não está escolhido.
  final double recuo;

  static const _anel = 3.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      escolhido: escolhido,
      child: Container(
        width: lado,
        height: lado,
        padding: EdgeInsets.all(escolhido ? _anel : recuo),
        decoration: escolhido
            ? BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.cores.verde, width: _anel),
              )
            : null,
        child: ClipOval(child: child),
      ),
    );
  }
}

/// «Pele» ou «Fundo» e os círculos das cores, com 48 de toque cada.
class _LinhaCores extends StatelessWidget {
  const _LinhaCores({
    required this.rotulo,
    required this.cores,
    required this.escolhida,
    required this.nome,
    required this.onEscolher,
  });

  final String rotulo;
  final List<Color> cores;
  final int escolhida;
  final String Function(int) nome;
  final ValueChanged<int> onEscolher;

  static const _circulo = 36.0;

  /// O que o nome («Fundo») precisa ao lado das cores, à letra normal.
  static const _nome = 72.0;

  @override
  Widget build(BuildContext context) {
    final nome = Text(
      rotulo,
      style: context.letra.tituloCartao.copyWith(fontSize: 18),
    );
    final opcoes = Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, cor) in cores.indexed)
          _Opcao(
            lado: Altura.toque,
            recuo: (Altura.toque - _circulo) / 2,
            escolhido: i == escolhida,
            rotulo: this.nome(i),
            onTap: () => onEscolher(i),
            child: SizedBox.square(
              dimension: _circulo,
              child: ColoredBox(color: cor),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, espaco) {
        final cabe =
            espaco.maxWidth - cores.length * Altura.toque >=
            MediaQuery.textScalerOf(context).scale(_nome);
        if (cabe) {
          return Row(
            children: [
              Expanded(child: nome),
              opcoes,
            ],
          );
        }
        // Estreito ou letra grande: o nome em cima, as cores por baixo.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            nome,
            FittedBox(fit: BoxFit.scaleDown, child: opcoes),
          ],
        );
      },
    );
  }
}

/// Os avatares a carregar: o avatar grande, os 12 desenhos, a pele, o fundo
/// e os botões, nos mesmos sítios, em cinzento.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  /// Os do catálogo: 12 desenhos, 5 tons de pele e 6 fundos.
  static const _desenhos = 12;
  static const _peles = 5;
  static const _fundos = 6;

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
                  const Center(child: Esqueleto.circulo(128)),
                  const SizedBox(height: 22),
                  LayoutBuilder(
                    builder: (context, limites) {
                      const entre = _Grelha._entre;
                      const porLinha = _Grelha._porLinha;
                      final lado =
                          (limites.maxWidth - entre * (porLinha - 1)) /
                          porLinha;
                      return Wrap(
                        spacing: entre,
                        runSpacing: entre,
                        children: [
                          for (var i = 0; i < _desenhos; i++)
                            Esqueleto.circulo(lado),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  _linha(context, 'Pele', _peles),
                  const SizedBox(height: 8),
                  _linha(context, 'Fundo', _fundos),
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

  /// O nome (que não depende dos dados) e as cores em cinzento.
  Widget _linha(BuildContext context, String rotulo, int cores) => Row(
    children: [
      Text(rotulo, style: context.letra.tituloCartao.copyWith(fontSize: 18)),
      const SizedBox(width: 12),
      // Num ecrã estreito, as cores encolhem em vez de transbordar.
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < cores; i++)
                const SizedBox.square(
                  dimension: Altura.toque,
                  child: Center(child: Esqueleto.circulo(_LinhaCores._circulo)),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}
