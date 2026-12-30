import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../progresso/data/repositorio_mapa.dart';
import '../domain/lugar.dart';
import 'anel_zona.dart';

/// Um carimbo do passaporte: um círculo branco com dois aros laranja, o
/// nome em arco por cima e por baixo, e ao meio o contorno da província
/// (Moçambique) ou a bandeira do país (o resto do mundo).
///
/// Sem [ganho], fica a cinzento, por ganhar.
class Carimbo extends ConsumerWidget {
  const Carimbo({
    super.key,
    required this.carimbo,
    required this.nome,
    required this.baixo,
    this.lado = 172,
    this.ganho = true,
    this.fundo = true,
    this.cor = Cor.laranja,
  });

  /// O id do carimbo: `mz:Nampula` ou o código do país (`tz`).
  final String carimbo;

  /// O nome de cima: «NAMPULA», «TANZÂNIA».
  final String nome;

  /// O nome de baixo: «MOÇAMBIQUE», ou o continente.
  final String baixo;
  final double lado;
  final bool ganho;

  /// O disco branco com sombra (Carimbado); sem ele, a tinta fica no papel
  /// do passaporte.
  final bool fundo;

  /// A tinta: laranja no Carimbado; no passaporte, vária.
  final Color cor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cor = ganho ? this.cor : context.cores.contorno;
    final deMocambique = Carimbos.deMocambique(carimbo);
    final meio = lado * 0.42;
    Widget centro;
    if (deMocambique) {
      final provincia = Carimbos.provinciaDe(carimbo);
      final contorno = ref
          .watch(mapaMocambiqueProvider)
          .value
          ?.provincias[Carimbos.contorno(provincia)];
      centro = contorno == null
          ? SizedBox.square(dimension: meio)
          : CustomPaint(
              size: Size.square(meio),
              painter: PintorContorno(
                contorno,
                cor: cor,
                // A cidade de Maputo usa o contorno de Maputo com um ponto.
                ponto: provincia == Carimbos.provincias.first,
              ),
            );
    } else {
      // A bandeira vai um pouco torta, como carimbada à mão.
      final bandeira = Transform.rotate(
        angle: -0.07,
        child: Bandeira(
          carimbo,
          largura: meio,
          altura: meio * 0.75,
          raio: 4,
          anel: Bandeira.contornoFino,
        ),
      );
      centro = ganho
          ? bandeira
          : ColorFiltered(
              colorFilter: const ColorFilter.matrix(_cinzento),
              child: Opacity(opacity: 0.5, child: bandeira),
            );
    }

    return Semantics(
      image: true,
      label: ganho ? 'Carimbo de $nome' : 'Carimbo de $nome, por ganhar',
      child: ExcludeSemantics(
        child: Container(
          width: lado,
          height: lado,
          decoration: fundo
              ? const BoxDecoration(
                  color: CorExtra.branco,
                  shape: BoxShape.circle,
                  boxShadow: Sombra.flutuante,
                )
              : null,
          child: CustomPaint(
            painter: _Aros(
              cima: nome.toUpperCase(),
              baixo: baixo.toUpperCase(),
              cor: cor,
            ),
            child: Center(child: centro),
          ),
        ),
      ),
    );
  }

  /// O nome de baixo dos carimbos do mundo.
  static const mundo = 'Cultura';

  /// Tira a cor à bandeira de um carimbo por ganhar.
  static const _cinzento = <double>[
    0.33, 0.33, 0.33, 0, 0, //
    0.33, 0.33, 0.33, 0, 0, //
    0.33, 0.33, 0.33, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

/// Os dois aros e os nomes em arco.
class _Aros extends CustomPainter {
  _Aros({
    required this.cima,
    required this.baixo,
    required this.cor,
    this.data,
  });

  final String cima;
  final String baixo;
  final Color cor;

  /// O dia, por dentro do aro de baixo («30 DEZ 2026»).
  final String? data;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final raio = size.shortestSide / 2;
    final traco = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke;
    canvas
      ..drawCircle(centro, raio * 0.88, traco..strokeWidth = raio * 0.04)
      ..drawCircle(centro, raio * 0.58, traco..strokeWidth = raio * 0.025);

    final letra = TextStyle(
      fontFamily: Letra.familia,
      fontSize: raio * 0.17,
      fontWeight: FontWeight.w800,
      letterSpacing: 0,
      color: cor,
    );
    _arco(canvas, centro, raio * 0.73, cima, letra, emCima: true);
    _arco(canvas, centro, raio * 0.73, baixo, letra, emCima: false);
    if (data case final data?) {
      final pequena = letra.copyWith(fontSize: raio * 0.11);
      _arco(canvas, centro, raio * 0.47, data, pequena, emCima: false);
    }
  }

  /// Escreve [texto] centrado no arco de cima (a ler da esquerda para a
  /// direita) ou no de baixo (também da esquerda para a direita).
  void _arco(
    Canvas canvas,
    Offset centro,
    double raio,
    String texto,
    TextStyle letra, {
    required bool emCima,
  }) {
    final letras = [
      for (final c in texto.characters)
        TextPainter(
          text: TextSpan(text: c, style: letra),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    final espaco = letra.fontSize! * 0.12;
    final comprimento =
        letras.fold<double>(0, (s, p) => s + p.width + espaco) - espaco;
    // O arco não passa de 150°: um nome comprido fica mais junto.
    final maximo = raio * math.pi * 150 / 180;
    final escala = comprimento > maximo ? maximo / comprimento : 1.0;
    var angulo =
        (emCima ? -math.pi / 2 : math.pi / 2) +
        (emCima ? -1 : 1) * comprimento * escala / raio / 2;
    for (final p in letras) {
      final passo = (p.width + espaco) * escala / raio;
      final meio = angulo + (emCima ? 1 : -1) * p.width * escala / raio / 2;
      canvas
        ..save()
        ..translate(
          centro.dx + raio * math.cos(meio),
          centro.dy + raio * math.sin(meio),
        )
        ..rotate(emCima ? meio + math.pi / 2 : meio - math.pi / 2)
        ..scale(escala, 1);
      p.paint(canvas, Offset(-p.width / 2, -p.height / 2));
      canvas.restore();
      angulo += (emCima ? 1 : -1) * passo;
    }
  }

  @override
  bool shouldRepaint(_Aros antigo) =>
      antigo.cima != cima ||
      antigo.baixo != baixo ||
      antigo.cor != cor ||
      antigo.data != data;
}

/// O carimbo de uma zona (`5-carimbado`, `9-passaporte`): o nome em arco
/// por cima, o contorno da zona ao meio, o dia e «Moçambique» ou «Volta ao
/// mundo» por baixo. Sem [dia], está por ganhar: um círculo tracejado com o
/// contorno bege e o nome.
class CarimboZona extends StatelessWidget {
  const CarimboZona({
    super.key,
    required this.zona,
    this.dia,
    this.lado = 172,
    this.fundo = true,
    this.cor = Cor.laranja,
  });

  final Zona zona;

  /// O dia em que foi ganho; `null`, por ganhar.
  final DateTime? dia;
  final double lado;

  /// O disco claro com sombra (Carimbado); sem ele, a tinta fica no papel.
  final bool fundo;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final dia = this.dia;
    if (dia == null) return _PorGanhar(zona: zona, lado: lado);
    return Semantics(
      image: true,
      label: 'Carimbo de ${zona.nome}',
      child: ExcludeSemantics(
        child: Container(
          width: lado,
          height: lado,
          decoration: fundo
              ? const BoxDecoration(
                  color: CorExtra.papelPassaporte,
                  shape: BoxShape.circle,
                  boxShadow: Sombra.flutuante,
                )
              : null,
          child: CustomPaint(
            painter: _Aros(
              cima: zona.nome.toUpperCase(),
              baixo: zona.baixo.toUpperCase(),
              data: diaDoCarimbo(dia),
              cor: cor,
            ),
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: lado * 0.05),
                child: ContornoZona(zona.id, cor: cor, lado: lado * 0.3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «30 DEZ 2026».
String diaDoCarimbo(DateTime dia) =>
    '${dia.day} ${_meses[dia.month - 1]} ${dia.year}';

const _meses = [
  'JAN',
  'FEV',
  'MAR',
  'ABR',
  'MAI',
  'JUN',
  'JUL',
  'AGO',
  'SET',
  'OUT',
  'NOV',
  'DEZ',
];

/// O lugar de um carimbo por ganhar: o círculo tracejado, o contorno bege
/// e o nome da zona.
class _PorGanhar extends StatelessWidget {
  const _PorGanhar({required this.zona, required this.lado});

  final Zona zona;
  final double lado;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Carimbo de ${zona.nome}, por ganhar',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: lado,
          child: CustomPaint(
            painter: Tracejado(cores: context.cores),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ContornoZona(
                  zona.id,
                  cor: CorExtra.arcoPassaporte,
                  lado: lado * 0.38,
                ),
                SizedBox(height: lado * 0.02),
                Text(
                  zona.nome,
                  maxLines: 1,
                  style: context.letra.opcao.copyWith(
                    fontSize: (lado * 0.12).clamp(12, 17),
                    color: context.cores.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// O círculo tracejado de um carimbo por ganhar.
class Tracejado extends CustomPainter {
  const Tracejado({required this.cores});

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  @override
  void paint(Canvas canvas, Size size) {
    final raio = size.shortestSide / 2 * 0.92;
    final centro = size.center(Offset.zero);
    final traco = Paint()
      ..color = cores.vaga
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const tracos = 30;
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
  bool shouldRepaint(Tracejado antigo) => antigo.cores != cores;
}
