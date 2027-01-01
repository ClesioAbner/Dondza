import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// As páginas de entrar e de criar conta (`autenticacao-dondza`): em cima a
/// faixa verde com a seta, o título e o Dondo; por baixo, a folha com os
/// cantos de cima arredondados, onde ficam os campos.
///
/// - A faixa tem [altura] a contar do topo do ecrã do design (196; 178 em
///   Criar conta; 330 em Já usou este telemóvel). O Dondo fica atrás da
///   folha.
/// - **Com o teclado aberto** a faixa encolhe para 104, o título passa a
///   uma linha ao lado da seta e o Dondo sai, em 200 ms. [compacta] deixa-a
///   sempre assim (Como te chamas?).
/// - A folha faz scroll em ecrãs baixos: o campo e o botão vêem-se sempre.
///   O [rodape] fica no fundo quando há espaço.
class PaginaConta extends StatelessWidget {
  const PaginaConta({
    super.key,
    required this.titulo,
    required this.onVoltar,
    required this.corpo,
    this.pose,
    this.altura = alturaNormal,
    this.rodape,
    this.compacta = false,
    this.margemTopo,
  });

  final String titulo;
  final VoidCallback onVoltar;

  /// Os campos e os botões, de cima para baixo.
  final List<Widget> corpo;

  /// O Dondo da faixa (nenhum em [compacta]).
  final PoseDondo? pose;
  final double altura;
  final Widget? rodape;
  final bool compacta;

  /// O espaço entre o topo da folha e o primeiro campo; `null`, o normal.
  /// Criar conta começa pelos botões das redes, mais perto do topo.
  final double? margemTopo;

  static const alturaNormal = 196.0;
  static const alturaCriar = 178.0;
  static const alturaGrande = 330.0;
  static const alturaCompacta = 104.0;

  /// A barra de estado do design: as alturas contam a partir do topo dela.
  static const _barraDesign = 40.0;

  static const _mudar = Duration(milliseconds: 200);

  bool get _grande => altura >= alturaGrande;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final teclado = media.viewInsets.bottom > 0;
    final curta = compacta || teclado;
    final topo = media.padding.top;
    final faixa = topo + (curta ? alturaCompacta : altura) - _barraDesign;
    final duracao = context.semMovimento ? Duration.zero : _mudar;
    final pose = this.pose;
    final rodape = this.rodape;

    final folha = DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.conta.folha,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Raio.folha),
        ),
      ),
      child: CustomScrollView(
        slivers: [
          // O espaço vai dentro do SliverFillRemaining: num SliverPadding, o
          // de baixo ficava fora do ecrã e a página fazia scroll à toa.
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Margem.ecra,
                margemTopo ?? (_grande ? 30 : 26),
                Margem.ecra,
                (teclado ? 16 : media.padding.bottom + 4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...corpo,
                  if (rodape != null && !teclado) ...[
                    const Spacer(),
                    const SizedBox(height: 24),
                    rodape,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CoresConta.faixa,
        body: Column(
          children: [
            AnimatedContainer(
              duration: duracao,
              curve: Movimento.curva,
              height: faixa,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (pose != null && !compacta)
                    _Dondo(
                      pose: pose,
                      grande: _grande,
                      visivel: !curta,
                      duracao: duracao,
                    ),
                  // O título grande, em baixo à esquerda.
                  if (!compacta)
                    Positioned(
                      left: Margem.ecra,
                      right: _grande ? 150 : 160,
                      bottom: _grande ? 30 : 20,
                      child: AnimatedOpacity(
                        opacity: curta ? 0 : 1,
                        duration: duracao,
                        child: ExcludeSemantics(
                          excluding: curta,
                          child: _Titulo(titulo, grande: _grande),
                        ),
                      ),
                    ),
                  // A seta e, com o teclado, o título numa linha.
                  Positioned(
                    left: Margem.ecra + Topo.recuo - 24,
                    right: Margem.ecra,
                    top: topo + 4,
                    child: Row(
                      children: [
                        BotaoIcone(
                          icone: Icones.voltar,
                          rotulo: 'Voltar',
                          cor: CorExtra.branco,
                          onTap: onVoltar,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: AnimatedOpacity(
                            opacity: curta ? 1 : 0,
                            duration: duracao,
                            child: ExcludeSemantics(
                              excluding: !curta,
                              child: _Titulo(titulo, linha: true),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: folha),
          ],
        ),
      ),
    );
  }
}

/// O título branco da faixa: 36 em duas linhas, 44 em Já usou este
/// telemóvel, 26 numa linha ao lado da seta.
class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {this.grande = false, this.linha = false});

  final String texto;
  final bool grande;
  final bool linha;

  @override
  Widget build(BuildContext context) {
    final tamanho = linha ? 26.0 : (grande ? 46.0 : 37.0);
    return Semantics(
      header: true,
      child: Text(
        linha ? texto.replaceAll('\n', ' ') : texto,
        maxLines: linha ? 1 : null,
        overflow: linha ? TextOverflow.ellipsis : null,
        style: context.letra.pergunta.copyWith(
          fontSize: tamanho,
          fontWeight: FontWeight.w900,
          height: linha ? 1.2 : 0.98,
          letterSpacing: -tamanho * 0.045,
          color: CorExtra.branco,
        ),
      ),
    );
  }
}

/// O Dondo à direita da faixa, com o fundo escondido atrás da folha. Sai
/// quando a faixa encolhe.
class _Dondo extends StatelessWidget {
  const _Dondo({
    required this.pose,
    required this.grande,
    required this.visivel,
    required this.duracao,
  });

  final PoseDondo pose;
  final bool grande;
  final bool visivel;
  final Duration duracao;

  @override
  Widget build(BuildContext context) {
    final tamanho = grande ? 300.0 : 170.0;
    return Positioned(
      right: grande ? -14 : 30,
      bottom: grande ? -58 : -26,
      width: tamanho,
      height: tamanho,
      child: AnimatedOpacity(
        opacity: visivel ? 1 : 0,
        duration: duracao,
        child: ExcludeSemantics(
          child: Imagem(pose.imagem, largura: tamanho, altura: tamanho),
        ),
      ),
    );
  }
}
