import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/tentativa.dart';

/// As opções da pergunta de aquecimento. Curtas (até 4 letras, como «25»
/// ou «Au»), vão as quatro numa fila; senão, duas por linha. Com duas
/// opções (Português), são maiores.
///
/// A tocada fica verde se é a certa, ou vermelha se não é; depois de errar
/// pode tocar noutra. O estado diz-se também por texto, não só pela cor.
class OpcoesAquecimento extends StatelessWidget {
  const OpcoesAquecimento({
    super.key,
    required this.tentativa,
    required this.onEscolher,
    this.escuro = false,
  });

  final Tentativa tentativa;
  final ValueChanged<int> onEscolher;

  /// Num cartão escuro (Informática).
  final bool escuro;

  static const _entre = 8.0;
  static const _curta = 4;

  @override
  Widget build(BuildContext context) {
    final opcoes = tentativa.pergunta.opcoes;
    final grandes = opcoes.length == 2;
    final numaFila =
        grandes ||
        opcoes.length == 4 && opcoes.every((o) => o.length <= _curta);
    final porLinha = numaFila ? opcoes.length : 2;
    final altura = grandes ? 60.0 : (numaFila ? 55.0 : 48.0);
    final letra = grandes ? 26.0 : (numaFila ? 22.0 : 20.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var inicio = 0; inicio < opcoes.length; inicio += porLinha) ...[
          if (inicio > 0) const SizedBox(height: _entre),
          Row(
            children: [
              for (var i = inicio; i < inicio + porLinha; i++) ...[
                if (i > inicio) const SizedBox(width: _entre),
                Expanded(
                  child: i < opcoes.length
                      ? _Opcao(
                          texto: opcoes[i],
                          estado: _estado(i),
                          altura: altura,
                          letra: letra,
                          escuro: escuro,
                          onTap: tentativa.acertou ? null : () => onEscolher(i),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  _EstadoOpcao _estado(int i) => switch (tentativa.escolhida) {
    final escolhida? when escolhida == i =>
      tentativa.acertou ? _EstadoOpcao.certa : _EstadoOpcao.errada,
    _ => _EstadoOpcao.livre,
  };
}

enum _EstadoOpcao { livre, certa, errada }

class _Opcao extends StatelessWidget {
  const _Opcao({
    required this.texto,
    required this.estado,
    required this.altura,
    required this.letra,
    required this.escuro,
    required this.onTap,
  });

  final String texto;
  final _EstadoOpcao estado;
  final double altura;
  final double letra;
  final bool escuro;
  final VoidCallback? onTap;

  static const _raio = 14.0;

  @override
  Widget build(BuildContext context) {
    final (fundo, tinta) = switch (estado) {
      _EstadoOpcao.certa => (context.cores.verdeCheio, CorExtra.branco),
      _EstadoOpcao.errada => (context.cores.erro, CorExtra.branco),
      _EstadoOpcao.livre when escuro => (
        context.cores.verdeCheio.withValues(alpha: 0.4),
        CorExtra.branco,
      ),
      _EstadoOpcao.livre => (context.cores.menta, context.cores.texto),
    };
    final rotulo = switch (estado) {
      _EstadoOpcao.certa => '$texto, resposta certa',
      _EstadoOpcao.errada => '$texto, resposta errada',
      _EstadoOpcao.livre => texto,
    };
    return Tocavel(
      rotulo: rotulo,
      escolhido: estado != _EstadoOpcao.livre,
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.semMovimento ? Duration.zero : Movimento.pose,
        constraints: BoxConstraints(minHeight: altura),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(_raio),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            texto,
            maxLines: 1,
            style: TextStyle(
              fontFamily: Letra.familia,
              fontSize: letra,
              fontWeight: FontWeight.w800,
              letterSpacing: -letra * 0.02,
              color: tinta,
            ),
          ),
        ),
      ),
    );
  }
}
