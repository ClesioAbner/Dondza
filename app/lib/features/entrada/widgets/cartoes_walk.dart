import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Os cartões brancos que flutuam sobre a foto da apresentação: uma
/// pergunta (Walk1), os níveis (Walk2) e um duelo (Walk3). São ilustrações:
/// o leitor de ecrã lê só o título e o texto da página.

/// Caixa branca comum dos 3 cartões.
class _Caixa extends StatelessWidget {
  const _Caixa({required this.child, required this.padding, this.raio = 20});

  final Widget child;
  final EdgeInsets padding;
  final double raio;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(raio),
          boxShadow: Sombra.flutuante,
        ),
        child: child,
      ),
    );
  }
}

/// Etiqueta redonda pequena («Matemática», «AO VIVO»).
class _Etiqueta extends StatelessWidget {
  const _Etiqueta(
    this.texto, {
    required this.fundo,
    required this.cor,
    this.tamanho = 11,
  });

  final String texto;
  final Color fundo;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(Raio.pilula),
      ),
      child: Text(
        texto,
        style: Letra.pequena.copyWith(
          fontSize: tamanho,
          fontWeight: FontWeight.w800,
          color: cor,
        ),
      ),
    );
  }
}

/// Walk1: «Quanto é 7 × 8?» com a resposta certa marcada.
class CartaoPerguntaWalk extends StatelessWidget {
  const CartaoPerguntaWalk({super.key});

  @override
  Widget build(BuildContext context) {
    return _Caixa(
      raio: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 7,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const _Etiqueta(
                'Matemática',
                fundo: Cor.superficie,
                cor: Cor.verdeEscuro,
              ),
              Text(
                '+10 XP',
                style: Letra.contador.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Cor.laranja,
                ),
              ),
            ],
          ),
          Text(
            'Quanto é 7 × 8?',
            style: Letra.botao.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const _OpcaoMini('54'),
          const _OpcaoMini('56', certa: true),
        ],
      ),
    );
  }
}

class _OpcaoMini extends StatelessWidget {
  const _OpcaoMini(this.texto, {this.certa = false});

  final String texto;
  final bool certa;

  @override
  Widget build(BuildContext context) {
    const estilo = Letra.contador;
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: certa ? CorExtra.verdeCerto : CorExtra.branco,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: certa ? Cor.verde : Cor.linha, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(texto, style: estilo),
          if (certa) Text('✓', style: estilo.copyWith(color: Cor.verdeEscuro)),
        ],
      ),
    );
  }
}

/// Walk2: os 3 níveis, com o Iniciante feito e o Médio a seguir.
class CartaoNiveisWalk extends StatelessWidget {
  const CartaoNiveisWalk({super.key});

  static const _niveis = [
    (simbolo: '✓', nome: 'Iniciante', fundo: Cor.verde, cor: CorExtra.branco),
    (simbolo: '★', nome: 'Médio', fundo: Cor.laranja, cor: CorExtra.branco),
    (
      simbolo: '3',
      nome: 'Difícil',
      fundo: Cor.superficie,
      cor: Cor.textoSecundario,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: _Caixa(
        padding: const EdgeInsets.fromLTRB(8, 14, 8, 0),
        child: Stack(
          children: [
            // A linha que liga os níveis: verde até ao meio.
            Positioned(
              left: 58,
              right: 58,
              top: 21,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  gradient: const LinearGradient(
                    colors: [Cor.verde, Cor.verde, Cor.linha, Cor.linha],
                    stops: [0, 0.5, 0.5, 1],
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final nivel in _niveis)
                  Expanded(
                    child: Column(
                      spacing: 6,
                      children: [
                        _Bola(
                          nivel.simbolo,
                          fundo: nivel.fundo,
                          cor: nivel.cor,
                        ),
                        Text(
                          nivel.nome,
                          style: Letra.pequena.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Círculo de 44 com uma letra ou símbolo.
class _Bola extends StatelessWidget {
  const _Bola(
    this.texto, {
    required this.fundo,
    required this.cor,
    this.tamanho = 17,
  });

  final String texto;
  final Color fundo;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fundo, shape: BoxShape.circle),
      child: Text(
        texto,
        style: Letra.botao.copyWith(
          fontSize: tamanho,
          fontWeight: FontWeight.w800,
          color: cor,
        ),
      ),
    );
  }
}

/// Walk3: um duelo ao vivo, «Tu» 6 contra «Adélia» 4.
class CartaoDueloWalk extends StatelessWidget {
  const CartaoDueloWalk({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: _Caixa(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _Jogador(
              iniciais: 'Tu',
              nome: 'Tu',
              pontos: 6,
              fundo: Cor.verde,
              corPontos: Cor.laranja,
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                const _Etiqueta(
                  'AO VIVO',
                  fundo: Cor.laranja,
                  cor: CorExtra.branco,
                  tamanho: 10,
                ),
                Text(
                  'VS',
                  style: Letra.seccao.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Cor.textoSecundario,
                  ),
                ),
              ],
            ),
            const _Jogador(
              iniciais: 'AD',
              nome: 'Adélia',
              pontos: 4,
              fundo: CorExtra.tijolo,
              corPontos: Cor.texto,
            ),
          ],
        ),
      ),
    );
  }
}

class _Jogador extends StatelessWidget {
  const _Jogador({
    required this.iniciais,
    required this.nome,
    required this.pontos,
    required this.fundo,
    required this.corPontos,
  });

  final String iniciais;
  final String nome;
  final int pontos;
  final Color fundo;
  final Color corPontos;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 4,
        children: [
          _Bola(iniciais, fundo: fundo, cor: CorExtra.branco, tamanho: 14),
          Text(nome, style: Letra.pequena),
          Text(
            '$pontos',
            style: Letra.destaque.copyWith(
              fontWeight: FontWeight.w800,
              color: corPontos,
            ),
          ),
        ],
      ),
    );
  }
}
