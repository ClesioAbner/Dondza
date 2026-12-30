import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/ronda.dart';
import '../../disciplinas/widgets/accoes_ronda.dart';

/// Uma pergunta da Marra (e do Sozinho): o topo, «Matemática, passo 3», a
/// pergunta, as respostas e, em baixo, «Confirmar» ou o painel da
/// correcção.
class PerguntaMarra extends StatelessWidget {
  const PerguntaMarra({
    super.key,
    required this.ronda,
    required this.contexto,
    required this.onEscolher,
    required this.onConfirmar,
    required this.onSeguinte,
    required this.onDenunciar,
    required this.onSair,
    this.voltaAAparecer = true,
  });

  final Ronda ronda;

  /// «Matemática, passo 3».
  final String contexto;
  final ValueChanged<int> onEscolher;
  final VoidCallback onConfirmar;
  final VoidCallback onSeguinte;
  final VoidCallback onDenunciar;
  final VoidCallback onSair;

  /// Na Marra, a errada volta: «Esta volta a aparecer.». No Sozinho, não.
  final bool voltaAAparecer;

  /// A margem dos lados da pergunta e das respostas.
  static const _margem = 20.0;

  static TextStyle _contexto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: Letra.alturaNormal,
    color: context.cores.textoSecundario,
  );

  static TextStyle _pergunta(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -1.2,
    color: context.cores.texto,
  );

  /// Uma marca por pergunta: as já passadas pela primeira resposta; a
  /// actual a laranja, ou a vermelho se a errou.
  List<MarcaPergunta> get _marcas => [
    for (var i = 0; i < ronda.total; i++)
      if (i == ronda.indice)
        ronda.correcao?.certa == false
            ? MarcaPergunta.errada
            : MarcaPergunta.actual
      else if (i < ronda.respostas.length)
        ronda.respostas[i].correcao.certa
            ? MarcaPergunta.certa
            : MarcaPergunta.errada
      else
        MarcaPergunta.porFazer,
  ];

  @override
  Widget build(BuildContext context) {
    final pergunta = ronda.atual;
    final correcao = ronda.correcao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, right: _margem),
          child: TopoMarra(
            marcas: _marcas,
            numero: ronda.indice + 1,
            onSair: onSair,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(_margem, 22, _margem, 24),
            child: Column(
              // Uma pergunta nova entra de novo.
              key: ValueKey(pergunta.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(contexto, style: _contexto(context)),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: Text(pergunta.enunciado, style: _pergunta(context)),
                ).entrar(context),
                const SizedBox(height: 28),
                Respostas(
                  opcoes: pergunta.opcoes,
                  estados: [
                    for (var i = 0; i < pergunta.opcoes.length; i++)
                      ronda.estadoDe(i),
                  ],
                  onEscolher: ronda.verificada ? null : onEscolher,
                ),
              ],
            ),
          ),
        ),
        if (correcao == null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra,
                8,
                Margem.ecra,
                8,
              ),
              child: Botao(
                'Confirmar',
                onTap: ronda.escolhida == null ? null : onConfirmar,
              ),
            ),
          )
        else
          PainelCorreccao(
            key: ValueKey('correccao-${pergunta.id}'),
            certa: correcao.certa,
            titulo: correcao.certa
                ? 'Certa.'
                : 'Era ${_semPonto(pergunta.opcoes[correcao.indiceCerto])}.',
            texto: [
              ?correcao.explicacao,
              if (!correcao.certa && voltaAAparecer) 'Esta volta a aparecer.',
            ].join(' '),
            botao: correcao.certa ? 'Próxima' : 'Percebi, próxima',
            onBotao: onSeguinte,
            onErro: onDenunciar,
          ),
      ],
    );
  }

  /// «144.» não fica «Era 144..».
  static String _semPonto(String texto) =>
      texto.endsWith('.') ? texto.substring(0, texto.length - 1) : texto;
}
