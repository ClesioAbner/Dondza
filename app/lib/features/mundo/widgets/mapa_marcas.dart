import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../../progresso/domain/mapa_mocambique.dart';
import '../../progresso/widgets/relevo_provincias.dart';
import '../domain/arrumar_nomes.dart';

/// Um ponto do mapa da Volta ao mundo: um lugar, uma língua ou um marco.
class MarcaMapa {
  const MarcaMapa({
    required this.nome,
    required this.ponto,
    this.feita = false,
  });

  final String nome;

  /// No desenho de 279×452.
  final Offset ponto;

  /// Um lugar feito: ponto laranja (os outros são verdes).
  final bool feita;
}

/// O mapa de Moçambique só a verde (`8-mapa-…`), com os pontos e os
/// nomes em etiquetas brancas, afastados para não se taparem. A marca
/// escolhida fica laranja. Com [caminho], uma linha liga as marcas pela
/// ordem: cheia entre as feitas, pontilhada no resto.
class MapaMarcas extends StatelessWidget {
  const MapaMarcas({
    super.key,
    required this.mapa,
    required this.marcas,
    required this.escolhida,
    required this.onEscolher,
    this.caminho = false,
    this.rotulo,
  });

  final MapaMocambique mapa;
  final List<MarcaMapa> marcas;
  final int? escolhida;
  final ValueChanged<int> onEscolher;
  final bool caminho;

  /// O que o leitor de ecrã diz de cada marca, se não for só o nome.
  final String Function(int indice)? rotulo;

  static const _letra = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    letterSpacing: -0.2,
    color: Cor.texto,
  );
  static const _folga = EdgeInsets.symmetric(horizontal: 9, vertical: 5);

  @override
  Widget build(BuildContext context) {
    final escalaTexto = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, limites) {
        final area = limites.biggest;
        final escala = math.min(
          area.width / mapa.largura,
          (area.height - _espessura) / mapa.altura,
        );
        final tamanhoMapa = Size(mapa.largura * escala, mapa.altura * escala);
        final origem = Offset(
          (area.width - tamanhoMapa.width) / 2,
          (area.height - tamanhoMapa.height - _espessura) / 2,
        );
        final pontos = [for (final m in marcas) origem + m.ponto * escala];
        final tamanhos =
            [
              for (final m in marcas)
                (TextPainter(
                  text: TextSpan(text: m.nome, style: _letra),
                  textDirection: TextDirection.ltr,
                  textScaler: escalaTexto,
                  maxLines: 1,
                )..layout()).size,
            ].map(
              (s) =>
                  Size(s.width + _folga.horizontal, s.height + _folga.vertical),
            );
        final nomes = arrumarNomes(
          pontos: pontos,
          tamanhos: tamanhos.toList(),
          limites: Offset.zero & area,
        );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: _Pintor(
                    mapa: mapa,
                    escala: escala,
                    origem: origem,
                    pontos: pontos,
                    marcas: marcas,
                    escolhida: escolhida,
                    caminho: caminho,
                  ),
                ),
              ),
            ),
            for (final (i, marca) in marcas.indexed)
              // O alvo de toque tem 48 de altura, centrado na etiqueta.
              Positioned(
                left: nomes[i].left,
                width: nomes[i].width,
                top: nomes[i].center.dy - Altura.toque / 2,
                height: Altura.toque,
                child: _Etiqueta(
                  nome: marca.nome,
                  escolhida: i == escolhida,
                  rotulo: rotulo?.call(i) ?? marca.nome,
                  onTap: () => onEscolher(i),
                ),
              ),
          ],
        );
      },
    );
  }

  static const _espessura = 8.0;
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({
    required this.nome,
    required this.escolhida,
    required this.rotulo,
    required this.onTap,
  });

  final String nome;
  final bool escolhida;
  final String rotulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      escolhido: escolhida,
      child: Center(
        child: Container(
          padding: MapaMarcas._folga,
          decoration: BoxDecoration(
            color: escolhida ? Cor.laranja : CorExtra.branco,
            borderRadius: BorderRadius.circular(Raio.botaoPequeno),
            boxShadow: Sombra.suave,
          ),
          child: Text(nome, maxLines: 1, style: MapaMarcas._letra),
        ),
      ),
    );
  }
}

class _Pintor extends CustomPainter {
  _Pintor({
    required this.mapa,
    required this.escala,
    required this.origem,
    required this.pontos,
    required this.marcas,
    required this.escolhida,
    required this.caminho,
  });

  final MapaMocambique mapa;
  final double escala;
  final Offset origem;
  final List<Offset> pontos;
  final List<MarcaMapa> marcas;
  final int? escolhida;
  final bool caminho;

  static const EstiloProvincia _verde = (
    face: CorExtra.verdeTopo,
    lado: Cor.sombraBotao,
    padrao: false,
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(origem.dx, origem.dy);
    pintarRelevo(
      canvas,
      mapa,
      escala: escala,
      espessura: MapaMarcas._espessura,
      estilo: (_) => _verde,
    );
    canvas.restore();
    if (caminho) _caminho(canvas);
    for (final (i, ponto) in pontos.indexed) {
      final laranja = marcas[i].feita || i == escolhida;
      canvas
        ..drawCircle(ponto, 8, Paint()..color = CorExtra.branco)
        ..drawCircle(
          ponto,
          5.5,
          Paint()..color = laranja ? Cor.laranja : Cor.verde,
        );
    }
  }

  /// A linha entre as marcas: cheia entre as feitas, pontilhada no resto.
  void _caminho(Canvas canvas) {
    final cheia = Paint()
      ..color = CorExtra.branco
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final ponto = Paint()..color = CorExtra.branco;
    for (var i = 1; i < pontos.length; i++) {
      final de = pontos[i - 1];
      final para = pontos[i];
      final meio = (de + para) / 2;
      final direccao = para - de;
      final dobra = Offset(-direccao.dy, direccao.dx) * 0.12;
      final linha = Path()
        ..moveTo(de.dx, de.dy)
        ..quadraticBezierTo(
          meio.dx + dobra.dx,
          meio.dy + dobra.dy,
          para.dx,
          para.dy,
        );
      if (marcas[i - 1].feita && marcas[i].feita) {
        canvas.drawPath(linha, cheia);
        continue;
      }
      for (final metrica in linha.computeMetrics()) {
        for (var d = 0.0; d < metrica.length; d += 9) {
          final tangente = metrica.getTangentForOffset(d);
          if (tangente == null) continue;
          canvas.drawCircle(tangente.position, 1.6, ponto);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Pintor antigo) =>
      antigo.escala != escala ||
      antigo.origem != origem ||
      antigo.escolhida != escolhida ||
      antigo.marcas != marcas ||
      antigo.caminho != caminho;
}
