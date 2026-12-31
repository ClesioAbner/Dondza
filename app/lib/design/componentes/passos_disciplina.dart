import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';
import 'topo.dart';

/// Os passos de uma disciplina: Escolhe → Percebe → Experimenta → Pratica.
/// Escolher é a pilha de cadernos; os três traços contam os outros.
enum PassoDisciplina {
  percebe('Percebe'),
  experimenta('Experimenta'),
  pratica('Pratica');

  const PassoDisciplina(this.nome);

  final String nome;
}

/// Três traços, o feito a verde e o actual a laranja, e o nome do passo.
/// Aparece ao lado da seta em Percebe e em Experimenta.
class PassosDisciplina extends StatelessWidget {
  const PassosDisciplina(this.passo, {super.key});

  final PassoDisciplina passo;

  static const _traco = Size(22, 6);
  static const _entreTracos = 4.0;
  static const _antesNome = 11.0;
  static TextStyle _nome(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: Letra.alturaNormal,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    const passos = PassoDisciplina.values;
    return Semantics(
      label: '${passo.nome}, passo ${passo.index + 1} de ${passos.length}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final cada in passos) ...[
              if (cada.index > 0) const SizedBox(width: _entreTracos),
              Container(
                width: _traco.width,
                height: _traco.height,
                decoration: BoxDecoration(
                  color: switch (cada.index.compareTo(passo.index)) {
                    < 0 => context.cores.verdeCheio,
                    0 => Cor.laranja,
                    _ => context.cores.linha,
                  },
                  borderRadius: BorderRadius.circular(_traco.height / 2),
                ),
              ),
            ],
            const SizedBox(width: _antesNome),
            Flexible(
              child: Text(
                passo.nome,
                style: _nome(context),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O topo de Percebe e de Experimenta: a seta e, logo a seguir, os
/// [PassosDisciplina]. Com [atalho], um texto à direita (Percebe: «Já sei
/// isto»).
class TopoDisciplina extends StatelessWidget {
  const TopoDisciplina({
    super.key,
    required this.passo,
    required this.onVoltar,
    this.atalho,
    this.onAtalho,
  });

  final PassoDisciplina passo;
  final VoidCallback onVoltar;
  final String? atalho;
  final VoidCallback? onAtalho;

  /// A área do atalho sai 12 da margem, para o texto acabar nela.
  static const _folgaAtalho = 12.0;
  static TextStyle _atalho(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: Letra.alturaNormal,
    color: context.cores.verdeEscuro,
  );

  @override
  Widget build(BuildContext context) {
    // Como no [Topo]: a seta sai 10 da margem; os traços vêm logo a seguir.
    return SizedBox(
      height: Altura.topo,
      child: Stack(
        alignment: Alignment.centerLeft,
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(
              left: Altura.toque - Topo.recuo,
              right: atalho == null ? 0 : 96,
            ),
            child: PassosDisciplina(passo),
          ),
          if (atalho case final atalho?)
            Positioned(
              right: -_folgaAtalho,
              child: Tocavel(
                onTap: onAtalho,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: Altura.toque,
                    minWidth: Altura.toque,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _folgaAtalho,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Text(atalho, style: _atalho(context)),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: -Topo.recuo,
            child: BotaoIcone(
              icone: Icones.voltar,
              rotulo: 'Voltar',
              onTap: onVoltar,
            ),
          ),
        ],
      ),
    );
  }
}
