import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/conta/perfil.dart';
import '../../../design/design.dart';
import '../../perfil/widgets/foto_perfil.dart';
import '../domain/lugar.dart';
import '../domain/volta.dart';
import 'carimbo.dart';

/// A página do passaporte: a capa verde à volta, o papel com arcos, a
/// fotografia e o nome de quem viaja, e os 8 carimbos das zonas em duas
/// colunas (Moçambique e Mundo). Os que faltam são um círculo tracejado com
/// o contorno da zona.
class PaginaPassaporte extends StatelessWidget {
  const PaginaPassaporte({
    super.key,
    required this.perfil,
    required this.volta,
    required this.onZona,
  });

  final Perfil perfil;
  final VoltaAoMundo volta;

  /// Tocar num carimbo (ganho ou não) abre a lista da zona.
  final ValueChanged<Zona> onZona;

  static const _capa = 8.0;

  @override
  Widget build(BuildContext context) {
    final colunas = [
      ('Moçambique', volta.zonasEm(mocambique: true)),
      ('Mundo', volta.zonasEm(mocambique: false)),
    ];
    final linhas = colunas
        .map((c) => c.$2.length)
        .fold(0, (a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(_capa),
      decoration: BoxDecoration(
        color: context.cores.cartaoVerde,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        boxShadow: Sombra.cartao,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.cartaoGrande - _capa),
        child: CustomPaint(
          painter: const _Arcos(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Titular(perfil),
              Container(height: 1.5, color: CorExtra.arcoPassaporte),
              ColoredBox(
                color: CorExtra.arcoPassaporte.withValues(alpha: 0.35),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      for (final (nome, _) in colunas)
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              nome,
                              textAlign: TextAlign.center,
                              style: context.letra.destaque.copyWith(
                                fontSize: 17,
                                color: context.cores.textoApagado,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
                child: Column(
                  children: [
                    for (var i = 0; i < linhas; i++)
                      Row(
                        children: [
                          for (final (_, zonas) in colunas)
                            Expanded(
                              child: i < zonas.length
                                  ? _Casa(
                                      zona: zonas[i],
                                      dia: volta.carimbos[zonas[i].id],
                                      indice: volta.zonas.indexOf(zonas[i]),
                                      onTap: () => onZona(zonas[i]),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fotografia, o nome e «Moçambique» com a bandeira.
class _Titular extends StatelessWidget {
  const _Titular(this.perfil);

  final Perfil perfil;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Raio.botaoPequeno),
            child: FotoPerfil(perfil: perfil, tamanho: 84, redondo: false),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  perfil.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.tituloAba.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Bandeira(
                      'mz',
                      largura: 26,
                      altura: 18,
                      raio: 2,
                      anel: [],
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        Etapa.mocambique.nome,
                        style: context.letra.opcao.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
}

/// Uma casa da grelha: o carimbo ganho (um pouco torto, como à mão) ou
/// por ganhar.
class _Casa extends StatelessWidget {
  const _Casa({
    required this.zona,
    required this.dia,
    required this.indice,
    required this.onTap,
  });

  final Zona zona;
  final DateTime? dia;
  final int indice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Tocavel(
          onTap: onTap,
          child: LayoutBuilder(
            builder: (context, limites) {
              final carimbo = CarimboZona(
                zona: zona,
                dia: dia,
                lado: limites.biggest.shortestSide,
                fundo: false,
                cor: CorExtra.tintas[indice % CorExtra.tintas.length],
              );
              if (dia == null) return carimbo;
              return Transform.rotate(
                angle: ((indice * 7) % 5 - 2) * 0.03,
                child: carimbo,
              );
            },
          ),
        ),
      ),
    );
  }
}

/// O papel do passaporte: fiadas de arcos finos, como nos passaportes.
class _Arcos extends CustomPainter {
  const _Arcos();

  static const _raio = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = CorExtra.papelPassaporte,
    );
    final arco = Paint()
      ..color = CorExtra.arcoPassaporte
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    var linha = 0;
    for (var y = _raio; y < size.height + _raio; y += _raio * 1.2) {
      final desvio = linha.isEven ? 0.0 : _raio;
      for (var x = -_raio + desvio; x < size.width + _raio; x += _raio * 2) {
        for (final r in const [_raio, _raio * 0.66]) {
          canvas.drawArc(
            Rect.fromCircle(center: Offset(x, y), radius: r),
            math.pi,
            math.pi,
            false,
            arco,
          );
        }
      }
      linha++;
    }
  }

  @override
  bool shouldRepaint(_Arcos antigo) => false;
}
