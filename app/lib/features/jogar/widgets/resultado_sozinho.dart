import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/ronda.dart';
import '../domain/sozinho.dart';

/// O fim do Sozinho (`11-sozinho-resultado`): «8 em 10», a frase do Dondo,
/// as que falhou («Falta-te perceber estas», tocar abre a revisão nessa),
/// «Jogar outra vez» com a mesma escolha e «Rever as que falhei». Não conta
/// para os passos.
class ResultadoSozinho extends StatelessWidget {
  const ResultadoSozinho({
    super.key,
    required this.subtitulo,
    required this.ronda,
    required this.onJogarOutraVez,
    required this.onRever,
    required this.onFechar,
  });

  /// «Sozinho, tudo misturado».
  final String subtitulo;
  final Ronda ronda;
  final VoidCallback onJogarOutraVez;

  /// Abre a revisão na errada [inicio].
  final ValueChanged<int> onRever;
  final VoidCallback onFechar;

  @override
  Widget build(BuildContext context) {
    final erradas = ronda.erros;
    final certas = ronda.acertos;
    final total = ronda.total;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) onFechar();
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CabecaResultado(
              cor: CorCabeca.passou,
              subtitulo: subtitulo,
              titulo: '$certas em $total',
              corpo: fraseSozinho(certas: certas, total: total),
              dondo: certas * 2 >= total
                  ? EstadoDondo.festeja
                  : EstadoDondo.explica,
              onFechar: onFechar,
            ),
            Expanded(
              child: erradas.isEmpty
                  ? const SizedBox.shrink()
                  : ListaQueEsbate(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 30, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                'Falta-te perceber estas',
                                style: context.letra.titulo.copyWith(
                                  fontSize: 22,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ListaDondza(
                              alturaLinha: 76,
                              linhas: [
                                for (final (i, r) in erradas.indexed)
                                  LinhaLista(
                                    titulo: r.pergunta.enunciado,
                                    subtitulo: r.pergunta.origem,
                                    onTap: () => onRever(i),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Botao('Jogar outra vez', onTap: onJogarOutraVez),
                    const SizedBox(height: 6),
                    if (erradas.isEmpty)
                      Botao.texto('Voltar a Jogar', onTap: onFechar)
                    else
                      Botao.texto(
                        textoRever(erradas.length),
                        onTap: () => onRever(0),
                      ),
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
