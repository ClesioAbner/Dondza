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
    this.foto,
    this.contagem = 0,
    this.aSeguir = false,
  });

  final String nome;

  /// No desenho de 279×452.
  final Offset ponto;

  /// Um lugar feito: ponto laranja (os outros são verdes).
  final bool feita;

  /// Sem nomes (`8-mapa-lugares`): a fotografia redonda de um lugar já
  /// feito; sem ela, um ponto branco.
  final String? foto;

  /// Quantos estão feitos, num ponto que junta vários (a cidade de
  /// Maputo); com mais de um lugar, aparece no canto da fotografia.
  final int contagem;

  /// O lugar a seguir: a fotografia com o contorno laranja.
  final bool aSeguir;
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
    this.comNomes = true,
    this.rotulo,
  });

  final MapaMocambique mapa;
  final List<MarcaMapa> marcas;
  final int? escolhida;
  final ValueChanged<int> onEscolher;
  final bool caminho;

  /// Sem nomes, os lugares são fotografias redondas ou pontos brancos.
  final bool comNomes;

  /// O que o leitor de ecrã diz de cada marca, se não for só o nome.
  final String Function(int indice)? rotulo;

  static TextStyle _letra(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 14,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    letterSpacing: -0.2,
    color: context.cores.texto,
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
                  text: TextSpan(text: m.nome, style: _letra(context)),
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
                    comNomes: comNomes,
                  ),
                ),
              ),
            ),
            if (!comNomes)
              for (final (i, marca) in marcas.indexed)
                Positioned(
                  left: pontos[i].dx + _desvio(marca).dx - Altura.toque / 2,
                  top: pontos[i].dy + _desvio(marca).dy - Altura.toque / 2,
                  width: Altura.toque,
                  height: Altura.toque,
                  child: Tocavel(
                    onTap: () => onEscolher(i),
                    rotulo: rotulo?.call(i) ?? marca.nome,
                    escolhido: i == escolhida,
                    child: Center(
                      child: marca.foto == null
                          ? const SizedBox.shrink()
                          : _FotoMarca(marca),
                    ),
                  ),
                ),
            if (comNomes)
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

  /// A fotografia fica um pouco à esquerda do ponto, ligada por um traço.
  static Offset _desvio(MarcaMapa marca) =>
      marca.foto == null ? Offset.zero : const Offset(-34, -6);
}

/// A fotografia redonda de um lugar feito: contorno laranja no lugar a
/// seguir, branco nos outros, e o número de feitos quando junta vários.
class _FotoMarca extends StatelessWidget {
  const _FotoMarca(this.marca);

  final MarcaMapa marca;

  static const _lado = 42.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _lado,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: marca.aSeguir ? Cor.laranja : CorExtra.branco,
                width: 3,
              ),
              boxShadow: Sombra.suave,
            ),
            child: ClipOval(
              child: Imagem(
                marca.foto!,
                largura: _lado,
                altura: _lado,
                ajuste: BoxFit.cover,
                reduzir: true,
              ),
            ),
          ),
          if (marca.contagem > 1)
            Positioned(
              left: -8,
              top: -8,
              child: Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.cores.texto,
                  shape: BoxShape.circle,
                  border: Border.all(color: CorExtra.branco, width: 1.5),
                ),
                child: Text(
                  '${marca.contagem}',
                  style: context.letra.botao.copyWith(
                    fontSize: 12,
                    color: context.cores.sobreTexto,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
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
            color: escolhida ? Cor.laranja : context.cores.cartao,
            borderRadius: BorderRadius.circular(Raio.botaoPequeno),
            boxShadow: Sombra.suave,
          ),
          child: Text(nome, maxLines: 1, style: MapaMarcas._letra(context)),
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
    required this.comNomes,
  });

  final MapaMocambique mapa;
  final double escala;
  final Offset origem;
  final List<Offset> pontos;
  final List<MarcaMapa> marcas;
  final int? escolhida;
  final bool caminho;
  final bool comNomes;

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
    if (!comNomes) {
      _lugares(canvas);
      return;
    }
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

  /// Sem nomes: um ponto branco nos lugares por fazer; nos feitos, o traço
  /// até à fotografia e um ponto pequeno.
  void _lugares(Canvas canvas) {
    final anel = Paint()
      ..color = CorExtra.branco
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    for (final (i, ponto) in pontos.indexed) {
      final marca = marcas[i];
      if (marca.foto == null) {
        canvas
          ..drawCircle(ponto, 6.5, Paint()..color = _verde.face)
          ..drawCircle(ponto, 6.5, anel);
        continue;
      }
      final cor = marca.aSeguir ? Cor.laranja : CorExtra.branco;
      canvas
        ..drawLine(
          ponto + MapaMarcas._desvio(marca),
          ponto,
          Paint()
            ..color = cor
            ..strokeWidth = 3,
        )
        ..drawCircle(ponto, 4, Paint()..color = cor);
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
      antigo.caminho != caminho ||
      antigo.comNomes != comNomes;
}
