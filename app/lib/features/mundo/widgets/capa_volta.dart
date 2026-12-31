import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import 'janelas_aviao.dart';

/// A capa da Volta ao mundo (`0-capa`): o fundo verde, o ×, o título, a
/// frase, três janelas de avião com lugares lá fora, o texto e «Embarcar».
///
/// Fica até a pessoa tocar em «Embarcar»: nunca avança sozinha. O × volta
/// às Disciplinas. As cores são as mesmas nos dois temas.
class CapaVolta extends StatelessWidget {
  const CapaVolta({
    super.key,
    required this.onEmbarcar,
    required this.onFechar,
  });

  final VoidCallback onEmbarcar;
  final VoidCallback onFechar;

  /// O fundo da capa, igual no claro e no escuro.
  static const fundo = Color(0xFF245C3F);

  @override
  Widget build(BuildContext context) =>
      // O botão branco e as letras claras são os do tema claro também no
      // escuro.
      SempreClaro(child: Builder(builder: _capa));

  Widget _capa(BuildContext context) {
    final titulo = context.letra.tituloAba.copyWith(
      fontSize: 46,
      height: 1.05,
      letterSpacing: -1.8,
      color: CorExtra.branco,
    );
    final frase = context.letra.destaque.copyWith(
      fontSize: 20,
      color: CorExtra.textoSobreVerde,
    );
    final texto = context.letra.corpo.copyWith(
      fontSize: 18,
      color: CorExtra.brancoSuave,
    );
    return ColoredBox(
      color: fundo,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.abas - Topo.recuo,
                8,
                Margem.abas,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BotaoIcone(
                    icone: Icones.fechar,
                    rotulo: 'Fechar',
                    cor: CorExtra.branco,
                    onTap: onFechar,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Topo.recuo, 18, 0, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text('Volta ao mundo', style: titulo),
                        ),
                        const SizedBox(height: 10),
                        Text('Vamos juntos nessa viagem, bro.', style: frase),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // As janelas encolhem num ecrã baixo; o texto nunca.
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: JanelasAviao(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.abas,
                0,
                Margem.abas,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Vais conhecer lugares e culturas. A primeira paragem é '
                    'Moçambique.',
                    style: texto,
                  ),
                  const SizedBox(height: 24),
                  Botao.branco('Embarcar', onTap: onEmbarcar),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
