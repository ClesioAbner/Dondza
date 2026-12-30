import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../jogar/domain/jogador.dart';
import '../../jogar/domain/sozinho.dart';
import '../../jogar/widgets/resumo_batalha.dart';
import '../controlador_bandeiras.dart';

/// O fim das Bandeiras sozinho (`4-resultado-sozinho`): «8 em 10», a frase
/// do Dondo e as que falhou, com o nome (três à vista, as outras com
/// scroll; com 10 em 10, essa parte desaparece). «Jogar outra vez» e
/// «Voltar às bandeiras».
class ResultadoBandeirasSozinho extends StatelessWidget {
  const ResultadoBandeirasSozinho({
    super.key,
    required this.jogo,
    required this.onJogarOutraVez,
    required this.onVoltar,
  });

  final JogoBandeiras jogo;
  final VoidCallback onJogarOutraVez;

  /// «Voltar às bandeiras» e o ×.
  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    final certas = jogo.pontosTu;
    final falhadas = [
      for (final (i, certa) in jogo.marcasTu.indexed)
        if (!certa) jogo.perguntas[i],
    ];
    return _Fim(
      onFechar: onVoltar,
      cabeca: CabecaResultado(
        cor: CorCabeca.passou,
        subtitulo: 'Bandeiras',
        titulo: '$certas em ${jogo.total}',
        corpo: fraseSozinho(certas: certas, total: jogo.total),
        dondo: certas * 2 >= jogo.total
            ? EstadoDondo.festeja
            : EstadoDondo.explica,
        onFechar: onVoltar,
      ),
      corpo: falhadas.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Olha bem para estas',
                    style: context.letra.titulo.copyWith(fontSize: 22),
                  ),
                ),
                const SizedBox(height: 14),
                ListaDondza(
                  alturaLinha: 100,
                  tamanhoIcone: 92,
                  grande: true,
                  linhas: [
                    for (final p in falhadas)
                      LinhaLista(
                        titulo: p.pergunta.opcoes[p.certa],
                        icone: Center(
                          child: Bandeira(
                            p.codigo,
                            largura: 92,
                            altura: 69,
                            anel: Bandeira.contornoFino,
                          ),
                        ),
                        onTap: null,
                      ),
                  ],
                ),
              ],
            ),
      principal: Botao('Jogar outra vez', onTap: onJogarOutraVez),
      segunda: Botao.texto('Voltar às bandeiras', onTap: onVoltar),
    );
  }
}

/// O fim contra o Dondo (`5-ganhaste-ao-dondo`, `5-ganhou-o-dondo`; o
/// empate como o `9-empate`): «7 contra 6» e o resumo dos dois. Não conta
/// para as batalhas ganhas.
class ResultadoBandeirasDondo extends StatelessWidget {
  const ResultadoBandeirasDondo({
    super.key,
    required this.jogo,
    required this.onJogarOutraVez,
    required this.onRever,
    required this.onVoltar,
  });

  final JogoBandeiras jogo;
  final VoidCallback onJogarOutraVez;
  final VoidCallback onRever;

  /// O × e, sem nenhuma falhada, «Voltar às bandeiras».
  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    final tu = jogo.pontosTu;
    final dondo = jogo.pontosDondo;
    final ganhou = tu > dondo;
    final falhadas = jogo.erradas.length;
    return _Fim(
      onFechar: onVoltar,
      cabeca: CabecaResultado(
        cor: ganhou ? CorCabeca.passou : CorCabeca.aindaNao,
        subtitulo: 'Bandeiras contra o Dondo',
        titulo: ganhou
            ? 'Ganhaste!'
            : tu < dondo
            ? 'Ganhou\no Dondo'
            : 'Empate!',
        corpo: '$tu contra $dondo',
        dondo: ganhou ? EstadoDondo.festeja : EstadoDondo.explica,
        pose: tu < dondo ? PoseDondo.festa : (ganhou ? null : PoseDondo.boa),
        onFechar: onVoltar,
      ),
      corpo: ResumoBatalha(
        adversario: Jogador.dondo,
        marcasTu: jogo.marcasTu,
        marcasAdversario: jogo.marcasDondo,
        total: jogo.total,
      ),
      principal: Botao(
        tu < dondo ? 'Quero desforra' : 'Jogar outra vez',
        onTap: onJogarOutraVez,
      ),
      segunda: falhadas == 0
          ? Botao.texto('Voltar às bandeiras', onTap: onVoltar)
          : Botao.texto(textoRever(falhadas), onTap: onRever),
    );
  }
}

/// O esqueleto dos dois fins: a cabeça, o corpo com scroll e os botões.
class _Fim extends StatelessWidget {
  const _Fim({
    required this.onFechar,
    required this.cabeca,
    required this.corpo,
    required this.principal,
    required this.segunda,
  });

  final VoidCallback onFechar;
  final Widget cabeca;
  final Widget? corpo;
  final Widget principal;
  final Widget segunda;

  @override
  Widget build(BuildContext context) {
    final corpo = this.corpo;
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
            cabeca,
            Expanded(
              child: corpo == null
                  ? const SizedBox.shrink()
                  : ListaQueEsbate(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                        child: corpo,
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
                  children: [principal, const SizedBox(height: 6), segunda],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
