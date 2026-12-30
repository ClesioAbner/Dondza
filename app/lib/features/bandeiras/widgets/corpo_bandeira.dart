import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';

/// O título de uma pergunta das Bandeiras (31, como nos PNG): «Toca na
/// bandeira» numa linha e o país na outra («do Malawi»).
class TituloBandeira extends StatelessWidget {
  const TituloBandeira(this.pergunta, {super.key});

  final PerguntaQuiz pergunta;

  static TextStyle _estilo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 31,
    fontWeight: FontWeight.w800,
    height: 1.12,
    letterSpacing: -1,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    final texto = pergunta.forma == FormaPergunta.escolherImagem
        ? pergunta.enunciado.replaceFirst('bandeira ', 'bandeira\n')
        : pergunta.enunciado;
    return Semantics(
      header: true,
      label: pergunta.enunciado,
      excludeSemantics: true,
      child: Text(texto, style: _estilo(context)),
    ).entrar(context);
  }
}

/// O corpo de uma pergunta das Bandeiras, por baixo do título: «De que país
/// é?» mostra a bandeira e os quatro nomes; «Toca na bandeira do Malawi»,
/// quatro bandeiras em 2 × 2. Serve o Sozinho, o Dondo e a sala.
class CorpoBandeira extends StatelessWidget {
  const CorpoBandeira({
    super.key,
    required this.pergunta,
    required this.estadoDe,
    required this.onEscolher,
    this.larguraBandeira = larguraBatalha,
    this.junto = const {},
  });

  /// A bandeira de «De que país é?» na batalha (292 × 219).
  static const larguraBatalha = 292.0;

  /// No Sozinho é mais pequena (224 × 168), para a folha de baixo nunca
  /// tapar as respostas.
  static const larguraSozinho = 224.0;

  final PerguntaQuiz pergunta;
  final EstadoOpcao Function(int opcao) estadoDe;

  /// `null` depois de responder.
  final ValueChanged<int>? onEscolher;
  final double larguraBandeira;

  /// A marca do outro numa opção (a cara do Dondo na que ele escolheu).
  final Map<int, ({Widget marca, String texto})> junto;

  @override
  Widget build(BuildContext context) {
    final estados = [
      for (var i = 0; i < pergunta.opcoes.length; i++) estadoDe(i),
    ];
    if (pergunta.forma == FormaPergunta.escolherImagem) {
      return _Grelha(
        pergunta: pergunta,
        estados: estados,
        onEscolher: onEscolher,
        junto: junto,
      );
    }
    final imagem = pergunta.imagem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (imagem != null)
          Center(
            child: LayoutBuilder(
              builder: (context, limites) {
                // Em ecrãs estreitos encolhe a bandeira, nunca as respostas.
                final largura = limites.maxWidth < larguraBandeira
                    ? limites.maxWidth
                    : larguraBandeira;
                return Semantics(
                  image: true,
                  label: 'A bandeira',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: Sombra.cartao,
                    ),
                    child: Bandeira(
                      imagem,
                      largura: largura,
                      altura: largura * 3 / 4,
                      raio: 14,
                      anel: Bandeira.contornoFino,
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 22),
        Respostas(
          opcoes: pergunta.opcoes,
          estados: estados,
          onEscolher: onEscolher,
          junto: junto,
        ),
      ],
    );
  }
}

/// «Toca na bandeira»: as quatro bandeiras, com o nome do país para o
/// leitor de ecrã. Depois de responder, a certa ganha o ✓ verde e a errada
/// o ✗ vermelho (além da cor); as outras ficam esbatidas.
class _Grelha extends StatelessWidget {
  const _Grelha({
    required this.pergunta,
    required this.estados,
    required this.onEscolher,
    required this.junto,
  });

  final PerguntaQuiz pergunta;
  final List<EstadoOpcao> estados;
  final ValueChanged<int>? onEscolher;
  final Map<int, ({Widget marca, String texto})> junto;

  static const _intervalo = 15.0;

  bool get _corrigida =>
      estados.any((e) => e == EstadoOpcao.certa || e == EstadoOpcao.errada);

  @override
  Widget build(BuildContext context) {
    final onEscolher = this.onEscolher;
    Widget casa(int i) => _Casa(
      nome: pergunta.opcoes[i],
      imagem: pergunta.imagensOpcoes[i],
      estado: estados[i],
      apagada: _corrigida && estados[i] == EstadoOpcao.normal,
      junto: junto[i],
      onTap: onEscolher == null ? null : () => onEscolher(i),
    );
    return Column(
      children: [
        for (var linha = 0; linha * 2 < pergunta.imagensOpcoes.length; linha++)
          Padding(
            padding: EdgeInsets.only(top: linha == 0 ? 0 : _intervalo),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: casa(linha * 2)),
                const SizedBox(width: _intervalo),
                Expanded(
                  child: linha * 2 + 1 < pergunta.imagensOpcoes.length
                      ? casa(linha * 2 + 1)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Casa extends StatelessWidget {
  const _Casa({
    required this.nome,
    required this.imagem,
    required this.estado,
    required this.apagada,
    required this.junto,
    required this.onTap,
  });

  final String nome;
  final String imagem;
  final EstadoOpcao estado;
  final bool apagada;
  final ({Widget marca, String texto})? junto;
  final VoidCallback? onTap;

  static const _raio = 26.0;
  static const _marca = 34.0;

  @override
  Widget build(BuildContext context) {
    final (borda, largura) = switch (estado) {
      EstadoOpcao.normal => (context.cores.contornoBloco, 1.0),
      EstadoOpcao.escolhida => (context.cores.texto, 3.0),
      EstadoOpcao.certa => (context.cores.verde, 3.5),
      EstadoOpcao.errada => (Cor.perigo, 3.5),
    };
    final marca = switch (estado) {
      EstadoOpcao.certa => (Icones.certo, context.cores.verde),
      EstadoOpcao.errada => (Icones.fechar, Cor.perigo),
      _ => null,
    };
    final junto = this.junto;
    final estadoTexto = switch (estado) {
      EstadoOpcao.certa => ', certa',
      EstadoOpcao.errada => ', errada',
      EstadoOpcao.escolhida => ', escolhida',
      EstadoOpcao.normal => '',
    };
    return Tocavel(
      onTap: onTap,
      escolhido: estado != EstadoOpcao.normal,
      rotulo: ['Bandeira $nome$estadoTexto', ?junto?.texto].join(', '),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Opacity(
            opacity: apagada ? 0.45 : 1,
            child: AspectRatio(
              aspectRatio: 169 / 152,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cores.cartao,
                  borderRadius: BorderRadius.circular(_raio),
                  border: Border.all(color: borda, width: largura),
                ),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: LayoutBuilder(
                    builder: (context, limites) => Bandeira(
                      imagem,
                      largura: limites.maxWidth,
                      altura: limites.maxHeight,
                      raio: 8,
                      anel: Bandeira.contornoFino,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (marca != null)
            Positioned(
              top: -5,
              right: -5,
              child: Container(
                width: _marca,
                height: _marca,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: marca.$2,
                  shape: BoxShape.circle,
                  border: Border.all(color: CorExtra.branco, width: 3),
                ),
                child: Icone(
                  marca.$1,
                  cor: CorExtra.branco,
                  tamanho: 18,
                  espessura: 3.5,
                ),
              ),
            ),
          if (junto != null)
            Positioned(
              right: 10,
              bottom: 10,
              child: SizedBox.square(
                dimension: 30,
                child: ExcludeSemantics(child: junto.marca),
              ),
            ),
        ],
      ),
    );
  }
}
