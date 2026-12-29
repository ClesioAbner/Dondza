import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/duelo.dart';
import 'riscos.dart';

/// O caderno aberto do Encontrámos (`6-jogar/3-encontramos`): duas páginas
/// pautadas com a margem vermelha, as argolas ao meio e, no centro, o
/// [centro] (a contagem 3, 2, 1).
///
/// [abrir] vai de 0 a 1: as páginas abrem-se a partir das argolas.
class CadernoAberto extends StatelessWidget {
  const CadernoAberto({
    super.key,
    required this.cima,
    required this.baixo,
    required this.centro,
    this.abrir = 1,
  });

  final Widget cima;
  final Widget baixo;
  final Widget centro;
  final double abrir;

  /// A altura de cada página.
  static const pagina = 288.0;

  static const _raio = Radius.circular(22);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: pagina * 2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Column(
            children: [
              _Folha(
                abrir: abrir,
                cantos: const BorderRadius.vertical(top: _raio),
                alinhamento: Alignment.bottomCenter,
                child: cima,
              ),
              _Folha(
                abrir: abrir,
                cantos: const BorderRadius.vertical(bottom: _raio),
                alinhamento: Alignment.topCenter,
                child: baixo,
              ),
            ],
          ),
          const _Argolas(),
          centro,
        ],
      ),
    );
  }
}

/// Uma página: branca, pautada, com a margem vermelha à esquerda.
class _Folha extends StatelessWidget {
  const _Folha({
    required this.abrir,
    required this.cantos,
    required this.alinhamento,
    required this.child,
  });

  final double abrir;
  final BorderRadius cantos;
  final Alignment alinhamento;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: alinhamento,
      transform: Matrix4.diagonal3Values(1, abrir.clamp(0.02, 1), 1),
      child: Container(
        height: CadernoAberto.pagina,
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: cantos,
          boxShadow: Sombra.suave,
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(painter: const _Pauta(), child: child),
      ),
    );
  }
}

/// As linhas da página (de 44 em 44) e a margem vermelha.
class _Pauta extends CustomPainter {
  const _Pauta();

  static const margem = 44.0;
  static const _entreLinhas = 44.0;

  @override
  void paint(Canvas canvas, Size size) {
    final linha = Paint()
      ..color = CorExtra.pauta
      ..strokeWidth = 1.2;
    for (var y = 42.0; y < size.height; y += _entreLinhas) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linha);
    }
    canvas.drawLine(
      const Offset(margem, 0),
      Offset(margem, size.height),
      Paint()
        ..color = CorExtra.margemCaderno
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Pauta antigo) => false;
}

/// A lombada verde e as seis argolas, três de cada lado do centro.
class _Argolas extends StatelessWidget {
  const _Argolas();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 38,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const SizedBox(
              height: 3,
              width: double.infinity,
              child: ColoredBox(color: Cor.sombraBotao),
            ),
            Row(
              children: [
                const SizedBox(width: 24),
                for (var i = 0; i < 3; i++) ...[
                  const _Argola(),
                  const Spacer(),
                ],
                const SizedBox(width: 110),
                for (var i = 0; i < 3; i++) ...[
                  const Spacer(),
                  const _Argola(),
                ],
                const SizedBox(width: 24),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Argola extends StatelessWidget {
  const _Argola();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        gradient: const LinearGradient(colors: CorExtra.argola),
      ),
    );
  }
}

/// O que vai numa página: o nome, o nível, as vitórias em riscos e a
/// fotografia presa com fita-cola. O Dondo diz «Só para treinar».
class PaginaJogador extends StatelessWidget {
  const PaginaJogador({
    super.key,
    required this.nome,
    required this.fotografia,
    required this.cor,
    this.nivel,
    this.vitorias,
    this.inclinacao = -0.06,
    this.cair = 1,
  });

  final String nome;
  final String? nivel;
  final int? vitorias;

  /// A cor dos riscos: verde para o adversário, laranja para ti.
  final Color cor;
  final Widget fotografia;

  /// A rotação da fotografia, em radianos.
  final double inclinacao;

  /// De 0 a 1: a fotografia cai no sítio.
  final double cair;

  @override
  Widget build(BuildContext context) {
    final vitorias = this.vitorias;
    final nivel = this.nivel;
    final secundario = Letra.corpo.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: Cor.textoSecundario,
    );
    return Stack(
      children: [
        Positioned(
          left: _Pauta.margem + 18,
          right: 150,
          top: 46,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  nome,
                  maxLines: 1,
                  style: Letra.tituloAba.copyWith(
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.8,
                    height: 1.05,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (nivel != null) Text(nivel, style: secundario),
              if (vitorias != null) ...[
                const SizedBox(height: 14),
                Riscos(vitorias, cor: cor),
                const SizedBox(height: 18),
                Text(
                  vitorias == 1 ? '1 ganha' : '$vitorias ganhas',
                  style: secundario.copyWith(fontSize: 17),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 14,
          top: 40,
          child: Opacity(
            opacity: cair.clamp(0, 1),
            child: Transform.translate(
              offset: Offset(0, -36 * (1 - cair)),
              child: Transform.rotate(
                angle: inclinacao,
                child: _Polaroide(fotografia),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A fotografia com moldura branca e um bocado de fita-cola em cima.
class _Polaroide extends StatelessWidget {
  const _Polaroide(this.fotografia);

  final Widget fotografia;

  static const lado = 112.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 9),
          decoration: const BoxDecoration(
            color: CorExtra.branco,
            boxShadow: Sombra.flutuante,
          ),
          child: SizedBox.square(dimension: lado, child: fotografia),
        ),
        Positioned(
          top: -8,
          child: Container(width: 62, height: 22, color: CorExtra.fitaCola),
        ),
      ],
    );
  }
}

/// O texto do leitor de ecrã de uma página.
String descricaoJogador(Jogador jogador) {
  final partes = [
    jogador.nome,
    if (jogador.bot) 'só para treinar',
    ?jogador.nivel,
    if (jogador.vitorias case final v?) v == 1 ? '1 vitória' : '$v vitórias',
  ];
  return partes.join(', ');
}
