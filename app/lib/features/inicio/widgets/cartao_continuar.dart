import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/caderno.dart';

/// O cartão verde da disciplina em curso: o nome, o nível e a lição, os 5
/// traços das lições do nível e o botão branco. O Dondo sai 18 por cima.
class CartaoContinuar extends StatelessWidget {
  const CartaoContinuar({
    super.key,
    required this.caderno,
    required this.onContinuar,
  });

  final Caderno caderno;
  final VoidCallback onContinuar;

  static const altura = 190.0;

  /// Quanto o Dondo sai por cima do cartão.
  static const saidaDondo = 18.0;

  static const _dondo = 186.0;

  /// O texto não passa por baixo do Dondo.
  static const _espacoDondo = 150.0;

  @override
  Widget build(BuildContext context) {
    final texto = caderno.comecado ? 'Continuar' : 'Começar';
    return Tocavel(
      onTap: onContinuar,
      rotulo: '$texto ${caderno.nome}. ${caderno.textoNivel}.',
      // 190 de altura; cresce com a letra grande, para nada sair do cartão.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: altura),
        child: Stack(
          // O conteúdo recebe o mínimo de 190: o botão fica sempre em baixo.
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(child: _Fundo()),
            const Positioned(
              top: -saidaDondo,
              right: -3,
              child: Imagem(
                'dondo3d/dondo3d_boa.png',
                largura: _dondo,
                altura: _dondo,
                reduzir: true,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, _espacoDondo, 19),
              // O botão fica em baixo: o resto em cima, e o que sobrar dos
              // 190 no meio.
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Nome(caderno.nome),
                      const SizedBox(height: 2),
                      Text(
                        caderno.textoNivel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Letra.corpo.copyWith(
                          fontSize: 16,
                          color: CorExtra.brancoSuave,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Tracos(
                        feitas: caderno.feitas,
                        emCurso: caderno.comecado,
                      ),
                      const SizedBox(height: 22),
                    ],
                  ),
                  _BotaoBranco(texto),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O nome da disciplina: numa linha a 30; se não couber («Artistas de
/// Moçambique»), em duas linhas a 24, sem cortar.
class _Nome extends StatelessWidget {
  const _Nome(this.nome);

  final String nome;

  static const _grande = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 30,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    letterSpacing: -1,
    color: CorExtra.branco,
  );

  static final _pequena = _grande.copyWith(
    fontSize: 24,
    height: 1.08,
    letterSpacing: -0.7,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final medida = TextPainter(
          text: TextSpan(text: nome, style: _grande),
          maxLines: 1,
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: limites.maxWidth);
        final cabe = !medida.didExceedMaxLines;
        medida.dispose();
        return Text(
          nome,
          maxLines: cabe ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: cabe ? _grande : _pequena,
        );
      },
    );
  }
}

class _Fundo extends StatelessWidget {
  const _Fundo();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(Raio.cartaoGrande)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Cor.verde, Cor.verdeEscuro],
        ),
        boxShadow: Sombra.cartao,
      ),
    );
  }
}

/// Os 5 traços das lições do nível: cheios os feitos, meio cheio o da
/// lição em curso, apagados os outros.
class _Tracos extends StatelessWidget {
  const _Tracos({required this.feitas, required this.emCurso});

  final int feitas;
  final bool emCurso;

  static const _total = 5;
  static const _largura = 27.0;
  static const _altura = 7.0;
  static const _intervalo = 5.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < _total; i++) ...[
            if (i > 0) const SizedBox(width: _intervalo),
            _traco(
              i < feitas
                  ? 1
                  : (emCurso && i == feitas)
                  ? 0.5
                  : 0,
            ),
          ],
        ],
      ),
    );
  }

  Widget _traco(double cheio) {
    return Container(
      width: _largura,
      height: _altura,
      decoration: BoxDecoration(
        color: CorExtra.brancoApagado,
        borderRadius: BorderRadius.circular(Raio.pilula),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: cheio,
        heightFactor: 1,
        child: const ColoredBox(color: CorExtra.branco),
      ),
    );
  }
}

/// O botão branco com o ▶ laranja e a base verde-escura de 4.
class _BotaoBranco extends StatelessWidget {
  const _BotaoBranco(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.botao),
        boxShadow: Sombra.relevo,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icone(Icones.jogar, cor: Cor.laranja, tamanho: 20, cheio: true),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Letra.opcao.copyWith(
                fontWeight: FontWeight.w800,
                color: Cor.verdeEscuro,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
