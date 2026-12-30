/// Os desenhos de Experimenta que não são só texto. As medidas vêm das
/// referências (design → 4-pergunta), num cartão de 345 de
/// largura; o [Encaixar] encolhe-os nos ecrãs pequenos.
library;

import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/aula.dart';
import 'lacuna.dart';

/// Sem [cor], a letra fica com a cor do texto do tema (a do
/// `DefaultTextStyle`).
TextStyle _letra(double tamanho, {Color? cor, double? altura}) => TextStyle(
  fontFamily: Letra.familia,
  fontSize: tamanho,
  fontWeight: FontWeight.w800,
  height: altura ?? 1.1,
  letterSpacing: -tamanho * 0.03,
  color: cor,
);

/// O papel quadriculado da Matemática: quadrados de 25.
class PapelQuadriculado extends CustomPainter {
  const PapelQuadriculado({required this.cor});

  /// A cor dos quadrados (a linha do tema).
  final Color cor;

  static const lado = 25.0;

  @override
  void paint(Canvas canvas, Size size) {
    final traco = Paint()
      ..color = cor
      ..strokeWidth = 1;
    for (var x = lado; x < size.width; x += lado) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), traco);
    }
    for (var y = lado; y < size.height; y += lado) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), traco);
    }
  }

  @override
  bool shouldRepaint(PapelQuadriculado antes) => antes.cor != cor;
}

/// A folha pautada do Português: linhas de 64 em 64 e a margem rosada.
class FolhaPautada extends CustomPainter {
  const FolhaPautada({required this.cor});

  /// A cor das linhas (a linha do tema).
  final Color cor;

  static const primeiraLinha = 69.0;
  static const entreLinhas = 64.0;
  static const margem = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final linha = Paint()
      ..color = cor
      ..strokeWidth = 1.2;
    for (var y = primeiraLinha; y < size.height; y += entreLinhas) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linha);
    }
    canvas.drawLine(
      const Offset(margem, 0),
      Offset(margem, size.height),
      Paint()
        ..color = Cor.laranja.withValues(alpha: 0.4)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(FolhaPautada antes) => antes.cor != cor;
}

/// A Física: a força F, a seta laranja a empurrar o bloco m e o chão.
class ForcaNoBloco extends StatelessWidget {
  const ForcaNoBloco({super.key});

  static const tamanho = Size(309, 140);

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: tamanho,
      child: CustomPaint(painter: _PintorForca(context.cores)),
    );
  }
}

class _PintorForca extends CustomPainter {
  _PintorForca(this.cores);

  final CoresDondza cores;

  /// O bloco de 111, assente no chão.
  static const _bloco = Rect.fromLTWH(140, 0, 111, 111);
  static const _chao = 113.0;

  @override
  void paint(Canvas canvas, Size size) {
    // O chão e as riscas por baixo.
    canvas.drawLine(
      const Offset(0, _chao),
      Offset(size.width, _chao),
      Paint()
        ..color = cores.texto
        ..strokeWidth = 4,
    );
    final risca = Paint()
      ..color = cores.contorno
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var x = 4.0; x < size.width - 10; x += 31) {
      canvas.drawLine(Offset(x + 14, _chao + 2), Offset(x, _chao + 24), risca);
    }
    // O bloco.
    canvas.drawRRect(
      RRect.fromRectAndRadius(_bloco, const Radius.circular(10)),
      Paint()..color = Cor.verde,
    );
    _escrever(canvas, 'm', _letra(54, cor: CorExtra.branco), _bloco.center);
    // A seta: a haste e a ponta, a tocar no bloco.
    final laranja = Paint()..color = Cor.laranja;
    const meio = 55.0;
    canvas
      ..drawRect(const Rect.fromLTRB(14, meio - 6.5, 108, meio + 6.5), laranja)
      ..drawPath(
        Path()
          ..moveTo(107, meio - 25)
          ..lineTo(_bloco.left - 2, meio)
          ..lineTo(107, meio + 25)
          ..close(),
        laranja,
      );
    _escrever(canvas, 'F', _letra(44, cor: cores.texto), const Offset(59, 18));
  }

  void _escrever(Canvas canvas, String texto, TextStyle estilo, Offset meio) {
    final letra = TextPainter(
      text: TextSpan(text: texto, style: estilo),
      textDirection: TextDirection.ltr,
    )..layout();
    letra.paint(canvas, meio - Offset(letra.width / 2, letra.height / 2));
    letra.dispose();
  }

  @override
  bool shouldRepaint(_PintorForca antes) => antes.cores != cores;
}

/// O quadrado da tabela periódica: o número, o símbolo (a lacuna) e o
/// nome. Lê-se do texto: «79 {r} Ouro».
class ElementoQuimico extends StatelessWidget {
  const ElementoQuimico(this.texto, this.lacuna, {super.key});

  final String texto;
  final Lacuna lacuna;

  @override
  Widget build(BuildContext context) {
    final [numero, nome, ...] = [
      ...texto.split(Aquecimento.marca).map((p) => p.trim()),
      '',
    ];
    return Center(
      child: Container(
        width: 214,
        height: 236,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: context.cores.cartao,
          border: Border.all(color: context.cores.verde, width: 5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(numero, style: _letra(20)),
            Expanded(
              child: Center(
                child: FittedBox(
                  child: Text(
                    lacuna.texto,
                    style: _letra(lacuna.resposta == null ? 96 : 72)
                        .copyWith(color: lacuna.cor),
                  ),
                ),
              ),
            ),
            Text(nome, textAlign: TextAlign.center, style: _letra(22)),
          ],
        ),
      ),
    );
  }
}

/// A linha do tempo da História: um ano grande e cinzento por linha, e o
/// acontecimento ao lado. «1962 Nasce a FRELIMO; …; {r} Independência».
class LinhaDoTempo extends StatelessWidget {
  const LinhaDoTempo(this.texto, this.lacuna, {super.key});

  final String texto;
  final Lacuna lacuna;

  static const _coluna = 138.0;

  @override
  Widget build(BuildContext context) {
    final marcos = [
      for (final marco in texto.split(';'))
        if (marco.trim() case final m when m.isNotEmpty)
          (ano: m.split(' ').first, nome: m.substring(m.indexOf(' ') + 1)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (:ano, :nome) in marcos)
          SizedBox(
            height: 72,
            child: Row(
              children: [
                SizedBox(
                  width: _coluna,
                  child: Text(
                    ano == Aquecimento.marca ? lacuna.texto : ano,
                    style: _letra(46).copyWith(
                      color: ano == Aquecimento.marca
                          ? lacuna.cor
                          : context.cores.contorno,
                      letterSpacing: -2.4,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    nome,
                    style: _letra(18).copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// O calendário da Cultura geral, aberto no 29 de Fevereiro.
class Calendario extends StatelessWidget {
  const Calendario({super.key});

  static const _raio = 18.0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 202,
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(_raio),
          border: Border.all(color: context.cores.linha, width: 2),
          boxShadow: Sombra.cartao,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 45,
              color: Cor.verde,
              alignment: Alignment.center,
              child: Text(
                'Fevereiro',
                style: _letra(
                  20,
                  cor: CorExtra.branco,
                ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text('29', style: _letra(104, altura: 1)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A capa do livro dos Artistas: o título, o traço laranja e, no lugar do
/// autor, a lacuna. «Terra Sonâmbula, de {r}».
class CapaLivro extends StatelessWidget {
  const CapaLivro(this.texto, this.lacuna, {super.key});

  final String texto;
  final Lacuna lacuna;

  static const _lombada = 10.0;

  @override
  Widget build(BuildContext context) {
    final titulo = texto
        .split(Aquecimento.marca)
        .first
        .replaceFirst(RegExp(r',?\s*de\s*$'), '')
        .trim();
    // Num fundo escuro, as cores claras da resposta.
    final autor = Lacuna(
      resposta: lacuna.resposta,
      certa: lacuna.certa,
      escuro: true,
      tema: lacuna.tema,
    );
    return Center(
      child: Container(
        width: 176,
        height: 236,
        decoration: const BoxDecoration(
          color: Cor.verdeEscuro,
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(4),
            right: Radius.circular(14),
          ),
          boxShadow: Sombra.flutuante,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: _lombada,
              decoration: const BoxDecoration(
                color: Cor.sombraBotao,
                borderRadius: BorderRadius.horizontal(left: Radius.circular(4)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 14, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: _letra(25, cor: CorExtra.branco, altura: 1.05),
                    ),
                    const Spacer(),
                    Container(height: 3, color: Cor.laranja),
                    const SizedBox(height: 14),
                    Text(
                      autor.texto,
                      style: _letra(
                        autor.resposta == null ? 15 : 17,
                        cor: autor.resposta == null
                            ? CorExtra.branco
                            : autor.cor,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A planta no vaso, com o gás a sair das folhas (Biologia).
class Planta extends StatelessWidget {
  const Planta({super.key});

  static const tamanho = Size(180, 190);

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      size: tamanho,
      child: CustomPaint(painter: _PintorPlanta()),
    );
  }
}

class _PintorPlanta extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // O caule.
    canvas.drawLine(
      const Offset(64, 44),
      const Offset(64, 126),
      Paint.from(traco)
        ..color = Cor.verdeEscuro
        ..strokeWidth = 6,
    );
    // A folha escura, à esquerda, e a clara, à direita.
    canvas.drawPath(
      Path()
        ..moveTo(63, 88)
        ..cubicTo(20, 88, 2, 60, 2, 25)
        ..cubicTo(40, 22, 63, 50, 63, 88),
      Paint()..color = Cor.verde,
    );
    canvas.drawPath(
      Path()
        ..moveTo(65, 62)
        ..cubicTo(68, 20, 100, 1, 130, 1)
        ..cubicTo(130, 40, 105, 62, 65, 62),
      Paint()..color = CorExtra.folhaClara,
    );
    // O gás que sai das folhas.
    final gas = Paint.from(traco)
      ..color = CorExtra.marcaRegua
      ..strokeWidth = 4;
    canvas
      ..drawPath(
        Path()
          ..moveTo(137, 58)
          ..quadraticBezierTo(158, 54, 169, 44),
        gas,
      )
      ..drawLine(const Offset(131, 81), const Offset(172, 81), gas);
    // O vaso: o rebordo e o corpo.
    canvas
      ..drawRect(
        const Rect.fromLTRB(10, 125, 118, 143),
        Paint()..color = CorExtra.ladoLaranja,
      )
      ..drawPath(
        Path()
          ..moveTo(19, 143)
          ..lineTo(109, 143)
          ..lineTo(98, 187)
          ..lineTo(28, 187)
          ..close(),
        Paint()..color = Cor.laranja,
      );
  }

  @override
  bool shouldRepaint(_PintorPlanta antigo) => false;
}
