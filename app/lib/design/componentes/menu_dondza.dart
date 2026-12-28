import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../letra.dart';
import '../medidas.dart';
import '../movimento.dart';
import 'imagem.dart';
import 'tocavel.dart';

/// Os 5 separadores do menu, pela ordem em que aparecem.
enum Aba {
  inicio('Início', 'inicio'),
  estudar('Estudar', 'estudar'),
  jogar('Jogar', 'jogar'),
  progresso('Progresso', 'progresso'),

  /// Mostra a fotografia da pessoa, não um ícone.
  perfil('Perfil', null);

  const Aba(this.rotulo, this.icone);

  final String rotulo;

  /// O nome do SVG em `assets/img/menu/` (o activo acaba em `_activo`).
  final String? icone;
}

/// O menu de baixo (`actualizacao-fluxo → 7-menu`): o separador activo sobe
/// como o de um caderno, com uma aba branca que desliza para ele. O ícone
/// sobe 5 e o texto 3; o texto fica a negrito, para o activo não se
/// distinguir só pela cor.
///
/// Pinta também a área segura de baixo, para a barra de gestos ficar sobre
/// branco.
class MenuDondza extends StatelessWidget {
  const MenuDondza({
    super.key,
    required this.atual,
    required this.onEscolher,
    required this.foto,
  });

  final Aba atual;
  final ValueChanged<Aba> onEscolher;

  /// A fotografia redonda da pessoa (ou as iniciais), para o Perfil, com
  /// [tamanhoFoto] de lado.
  final Widget foto;

  static const tamanhoFoto = 26.0;

  /// Como nas barras do Material, a letra cresce só até 130 %: o menu tem
  /// altura fixa e os nomes também estão no leitor de ecrã.
  static const _escalaMaxima = 1.3;

  @override
  Widget build(BuildContext context) {
    final baixo = MediaQuery.paddingOf(context).bottom;
    final duracao = context.semMovimento ? Duration.zero : Movimento.menu;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _escalaMaxima,
      child: Semantics(
        container: true,
        label: 'Principal',
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: atual.index.toDouble()),
          duration: duracao,
          curve: Movimento.curva,
          builder: (context, posicao, filhos) => CustomPaint(
            painter: _PintorMenu(posicao: posicao),
            child: filhos,
          ),
          child: Padding(
            padding: EdgeInsets.only(top: AbaMenu.altura, bottom: baixo),
            child: SizedBox(
              height: Altura.menu,
              child: Row(
                children: [
                  for (final aba in Aba.values)
                    Expanded(
                      child: _Separador(
                        aba: aba,
                        ativo: aba == atual,
                        duracao: duracao,
                        foto: foto,
                        onTap: () => onEscolher(aba),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador({
    required this.aba,
    required this.ativo,
    required this.duracao,
    required this.foto,
    required this.onTap,
  });

  final Aba aba;
  final bool ativo;
  final Duration duracao;
  final Widget foto;
  final VoidCallback onTap;

  static const _icone = 27.0;
  static const _cimaIcone = 12.0;
  static const _entreIconeTexto = 6.0;

  /// Quanto sobem o ícone e o texto no separador activo.
  static const _sobeIcone = 5.0;
  static const _sobeTexto = 3.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      escolhido: ativo,
      rotulo: aba.rotulo,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: ativo ? 1 : 0),
        duration: duracao,
        curve: Movimento.curva,
        builder: (context, subida, _) => Column(
          children: [
            const SizedBox(height: _cimaIcone),
            Transform.translate(
              offset: Offset(0, -_sobeIcone * subida),
              child: SizedBox.square(dimension: _icone, child: _simbolo()),
            ),
            const SizedBox(height: _entreIconeTexto),
            Transform.translate(
              offset: Offset(0, -_sobeTexto * subida),
              child: Text(
                aba.rotulo,
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
                style: Letra.pequena.copyWith(
                  color: ativo ? Cor.texto : Cor.textoSecundario,
                  fontWeight: ativo ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _simbolo() {
    final icone = aba.icone;
    if (icone != null) {
      final nome = ativo ? '${icone}_activo' : icone;
      return Imagem('menu/$nome.svg', largura: _icone, altura: _icone);
    }
    return Center(
      child: _FotoMenu(ativo: ativo, foto: foto),
    );
  }
}

/// A fotografia no separador Perfil: um anel fino cinzento, ou um anel
/// verde com uma folga branca quando é o activo. Os anéis não ocupam
/// espaço (como o `box-shadow` dos HTML).
class _FotoMenu extends StatelessWidget {
  const _FotoMenu({required this.ativo, required this.foto});

  final bool ativo;
  final Widget foto;

  static const _anelInativo = [
    BoxShadow(color: Cor.textoSecundario, spreadRadius: 1.5),
  ];

  /// Pintados por ordem: o verde por fora, a folga branca por cima.
  static const _anelAtivo = [
    BoxShadow(color: Cor.verde, spreadRadius: 4.5),
    BoxShadow(color: CorExtra.branco, spreadRadius: 2),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MenuDondza.tamanhoFoto,
      height: MenuDondza.tamanhoFoto,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: ativo ? _anelAtivo : _anelInativo,
      ),
      child: ExcludeSemantics(child: ClipOval(child: foto)),
    );
  }
}

/// A barra branca e a aba do separador activo, num só desenho. A aba tem a
/// curva `M0 13C9 13 10 0 20 0H78C88 0 89 13 98 13z` e fica centrada em
/// [posicao] (o índice do separador; fracções durante o deslize).
class _PintorMenu extends CustomPainter {
  const _PintorMenu({required this.posicao});

  final double posicao;

  static const _linha = 1.0;
  static const _desfoqueSombra = 6.0;
  static const _sombra = Color(0x121F2A22);

  @override
  void paint(Canvas canvas, Size size) {
    final contorno = _contorno(size.width);
    final forma = Path.from(contorno)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas
      ..drawPath(
        forma.shift(const Offset(0, -1)),
        Paint()
          ..color = _sombra
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            _desfoqueSombra,
          ),
      )
      ..drawPath(forma, Paint()..color = CorExtra.branco)
      ..drawPath(
        contorno,
        Paint()
          ..color = Cor.linha
          ..style = PaintingStyle.stroke
          ..strokeWidth = _linha,
      );
  }

  /// A linha de cima, da esquerda para a direita, a passar pela aba.
  Path _contorno(double largura) {
    const a = AbaMenu.altura;
    final centro = (posicao + 0.5) * largura / Aba.values.length;
    final x = centro - AbaMenu.largura / 2;
    return Path()
      ..moveTo(0, a)
      ..lineTo(x, a)
      ..cubicTo(x + 9, a, x + 10, 0, x + 20, 0)
      ..lineTo(x + 78, 0)
      ..cubicTo(x + 88, 0, x + 89, a, x + AbaMenu.largura, a)
      ..lineTo(largura, a);
  }

  @override
  bool shouldRepaint(_PintorMenu antigo) => antigo.posicao != posicao;
}
