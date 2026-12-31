import 'package:material_ui/material_ui.dart';

import '../../../core/nivel_trilha.dart';
import '../../../design/design.dart';

/// Como está um nível no cartão dos níveis do resultado.
enum EstadoNivelFim {
  /// Visto verde, «5 de 5».
  feito,

  /// Anel laranja, «Aberto».
  aberto,

  /// Bolinha cinzenta, «Em breve»: ainda não está escrito.
  emBreve,

  /// Cadeado, «Depois do Médio».
  fechado,
}

/// O cartão com os 3 níveis (`7-passaste-de-nivel`, `8-…`, `9-acabaste-…`).
class NiveisResultado extends StatelessWidget {
  const NiveisResultado({
    super.key,
    required this.estados,
    required this.passosPorNivel,
  });

  /// Um estado por nível, do Iniciante ao Difícil.
  final Map<NivelTrilha, EstadoNivelFim> estados;
  final int passosPorNivel;

  static const _margem = 14.0;
  static const _icone = 40.0;
  static const _entre = 14.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.lista),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: Column(
        children: [
          for (final (i, nivel) in NivelTrilha.values.indexed) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: _margem + _icone + _entre),
                child: SizedBox(
                  height: 1,
                  width: double.infinity,
                  child: ColoredBox(color: context.cores.separador),
                ),
              ),
            _Nivel(
              nivel: nivel,
              estado: estados[nivel] ?? EstadoNivelFim.fechado,
              passosPorNivel: passosPorNivel,
            ),
          ],
        ],
      ),
    );
  }
}

class _Nivel extends StatelessWidget {
  const _Nivel({
    required this.nivel,
    required this.estado,
    required this.passosPorNivel,
  });

  final NivelTrilha nivel;
  final EstadoNivelFim estado;
  final int passosPorNivel;

  String get _direita => switch (estado) {
    EstadoNivelFim.feito => '$passosPorNivel de $passosPorNivel',
    EstadoNivelFim.aberto => 'Aberto',
    EstadoNivelFim.emBreve => 'Em breve',
    EstadoNivelFim.fechado => [
      'Depois do',
      ?NivelTrilha.values.elementAtOrNull(nivel.index - 1)?.texto,
    ].join(' '),
  };

  @override
  Widget build(BuildContext context) {
    final fechado = estado == EstadoNivelFim.fechado;
    final direita = _direita;
    return Semantics(
      label: '${nivel.texto}, $direita',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 63,
          child: Padding(
            padding: const EdgeInsets.only(
              left: NiveisResultado._margem,
              right: 15,
            ),
            child: Row(
              children: [
                _Circulo(estado),
                const SizedBox(width: NiveisResultado._entre),
                Expanded(
                  child: Text(
                    nivel.texto,
                    style: TextStyle(
                      fontFamily: Letra.familia,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: Letra.alturaNormal,
                      color: fechado
                          ? context.cores.textoSecundario
                          : context.cores.texto,
                    ),
                  ),
                ),
                Text(
                  direita,
                  style: TextStyle(
                    fontFamily: Letra.familia,
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    height: Letra.alturaNormal,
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

class _Circulo extends StatelessWidget {
  const _Circulo(this.estado);

  final EstadoNivelFim estado;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: NiveisResultado._icone,
      height: NiveisResultado._icone,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (estado) {
          EstadoNivelFim.feito => context.cores.verdeCheio,
          EstadoNivelFim.aberto => context.cores.cartao,
          EstadoNivelFim.emBreve ||
          EstadoNivelFim.fechado => context.cores.contornoBloco,
        },
        border: estado == EstadoNivelFim.aberto
            ? Border.all(color: Cor.laranja, width: 3)
            : null,
      ),
      child: switch (estado) {
        EstadoNivelFim.feito => const Icone(
          Icones.certo,
          cor: CorExtra.branco,
          tamanho: 20,
          espessura: 2.6,
        ),
        EstadoNivelFim.aberto => const _Ponto(Cor.laranja),
        EstadoNivelFim.emBreve => _Ponto(context.cores.textoSecundario),
        EstadoNivelFim.fechado => Icone(
          Icones.cadeado,
          cor: context.cores.textoSecundario,
          tamanho: 16,
        ),
      },
    );
  }
}

class _Ponto extends StatelessWidget {
  const _Ponto(this.cor);

  final Color cor;

  @override
  Widget build(BuildContext context) => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: cor.withValues(alpha: cor == Cor.laranja ? 1 : 0.5),
    ),
  );
}
