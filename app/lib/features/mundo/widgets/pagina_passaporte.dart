import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../core/account/perfil.dart';
import '../../../design/design.dart';
import '../../perfil/widgets/foto_perfil.dart';
import '../domain/lugar.dart';
import '../domain/passaporte.dart';
import 'carimbo.dart';

/// A página do passaporte: a capa verde à volta, o papel com arcos, a
/// fotografia e o nome de quem viaja, e os carimbos três a três. Os que
/// faltam são um círculo tracejado.
class PaginaPassaporte extends StatelessWidget {
  const PaginaPassaporte({
    super.key,
    required this.perfil,
    required this.carimbos,
    required this.mocambique,
  });

  final Perfil perfil;

  /// Os 11 de Moçambique (ganhos ou não), ou os países ganhos.
  final List<CarimboPassaporte> carimbos;
  final bool mocambique;

  static const _capa = 8.0;
  static const _porLinha = 3;

  @override
  Widget build(BuildContext context) {
    // No Mundo, os vazios só acabam a última linha (pelo menos uma).
    final vazios = mocambique
        ? 0
        : carimbos.isEmpty
        ? _porLinha
        : (_porLinha - carimbos.length % _porLinha) % _porLinha;
    final casas = [
      for (final (i, c) in carimbos.indexed) _Casa(carimbo: c, indice: i),
      for (var i = 0; i < vazios; i++) const _Casa(),
    ];
    return Container(
      padding: const EdgeInsets.all(_capa),
      decoration: BoxDecoration(
        color: Cor.verdeEscuro,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
                child: Column(
                  children: [
                    for (var i = 0; i < casas.length; i += _porLinha)
                      Row(
                        children: [
                          for (var j = i; j < i + _porLinha; j++)
                            Expanded(
                              child: j < casas.length
                                  ? casas[j]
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
                  perfil.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Letra.tituloAba.copyWith(fontSize: 22),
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
                        style: Letra.opcao.copyWith(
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

/// Uma casa da grelha: o carimbo, o círculo tracejado com o nome (por
/// ganhar), ou só o círculo (um lugar vazio do Mundo).
class _Casa extends StatelessWidget {
  const _Casa({this.carimbo, this.indice = 0});

  final CarimboPassaporte? carimbo;
  final int indice;

  @override
  Widget build(BuildContext context) {
    final carimbo = this.carimbo;
    return AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: LayoutBuilder(
          builder: (context, limites) {
            final lado = limites.biggest.shortestSide;
            if (carimbo != null && carimbo.ganho) {
              final mz = Carimbos.deMocambique(carimbo.id);
              return Transform.rotate(
                // Carimbados à mão: cada um um pouco torto.
                angle: ((indice * 7) % 5 - 2) * 0.03,
                child: Carimbo(
                  carimbo: carimbo.id,
                  nome: carimbo.nome,
                  baixo: mz ? Etapa.mocambique.nome : Carimbo.mundo,
                  lado: lado,
                  fundo: false,
                  cor: CorExtra.tintas[indice % CorExtra.tintas.length],
                ),
              );
            }
            return Semantics(
              label: carimbo == null
                  ? 'Carimbo por ganhar'
                  : 'Carimbo de ${carimbo.nome}, por ganhar',
              child: CustomPaint(
                painter: const _Tracejado(),
                child: Center(
                  child: carimbo == null
                      ? null
                      : Padding(
                          padding: EdgeInsets.all(lado * 0.14),
                          child: ExcludeSemantics(
                            child: Text(
                              carimbo.nome,
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              style: Letra.opcao.copyWith(
                                fontSize: 16,
                                color: Cor.textoSecundario,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// O círculo tracejado de um carimbo por ganhar.
class _Tracejado extends CustomPainter {
  const _Tracejado();

  @override
  void paint(Canvas canvas, Size size) {
    final raio = size.shortestSide / 2 * 0.86;
    final centro = size.center(Offset.zero);
    final traco = Paint()
      ..color = CorExtra.vaga
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const tracos = 28;
    const passo = 2 * math.pi / tracos;
    for (var i = 0; i < tracos; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: centro, radius: raio),
        i * passo,
        passo * 0.55,
        false,
        traco,
      );
    }
  }

  @override
  bool shouldRepaint(_Tracejado antigo) => false;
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
