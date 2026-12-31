import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'opcao_resposta.dart';
import 'tocavel.dart';

/// As respostas de uma pergunta, as mesmas no quiz, na batalha e na sessão
/// de estudo: um bloco branco com cantos de 22 e linhas de 60, com A, B, C
/// e D a verde.
///
/// - Escolhida: fundo tinta.
/// - Certa: verde, com o visto.
/// - Errada: vermelha, com a cruz.
/// - Depois de corrigir, as outras ficam a 45 %.
///
/// O estado também vai por palavras para o leitor de ecrã, e pelo visto e
/// pela cruz: nunca só pela cor. Uma resposta longa cresce até 3 linhas.
class Respostas extends StatelessWidget {
  const Respostas({
    super.key,
    required this.opcoes,
    required this.estados,
    required this.onEscolher,
    this.junto = const {},
  });

  final List<String> opcoes;

  /// Uma marca ao lado de uma opção, pelo índice: a cara do Dondo na que
  /// ele escolheu. O texto é para o leitor de ecrã.
  final Map<int, ({Widget marca, String texto})> junto;

  /// O estado de cada opção, pela mesma ordem.
  final List<EstadoOpcao> estados;

  /// `null` depois de corrigir: já não se escolhe.
  final ValueChanged<int>? onEscolher;

  static const _letras = 'ABCDEFGH';
  static const _folga = 6.0;

  /// Já há certa ou errada: as outras apagam-se.
  bool get _corrigida =>
      estados.any((e) => e == EstadoOpcao.certa || e == EstadoOpcao.errada);

  @override
  Widget build(BuildContext context) {
    assert(opcoes.length == estados.length, 'Um estado por opção.');
    final onEscolher = this.onEscolher;
    return Container(
      padding: const EdgeInsets.all(_folga),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.lista),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: Column(
        children: [
          for (final (i, opcao) in opcoes.indexed) ...[
            if (i > 0)
              SizedBox(
                height: 1,
                width: double.infinity,
                child: ColoredBox(color: context.cores.separador),
              ),
            _Resposta(
              letra: _letras[i],
              texto: opcao,
              estado: estados[i],
              apagada: _corrigida && estados[i] == EstadoOpcao.normal,
              junto: junto[i],
              onTap: onEscolher == null ? null : () => onEscolher(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _Resposta extends StatelessWidget {
  const _Resposta({
    required this.letra,
    required this.texto,
    required this.estado,
    required this.apagada,
    required this.onTap,
    this.junto,
  });

  final ({Widget marca, String texto})? junto;

  final String letra;
  final String texto;
  final EstadoOpcao estado;
  final bool apagada;
  final VoidCallback? onTap;

  static const _raio = 16.0;

  /// O tamanho da marca do outro (a cara do Dondo).
  static const tamanhoJunto = 30.0;
  static const _larguraLetra = 36.0;

  String get _rotulo {
    final doOutro = junto;
    final base = doOutro == null
        ? '$letra, $texto'
        : '$letra, $texto, ${doOutro.texto}';
    return switch (estado) {
      EstadoOpcao.normal => base,
      EstadoOpcao.escolhida => '$base, escolhida',
      EstadoOpcao.certa => '$base, certa',
      EstadoOpcao.errada => '$base, errada',
    };
  }

  @override
  Widget build(BuildContext context) {
    final fundo = switch (estado) {
      EstadoOpcao.normal => null,
      EstadoOpcao.escolhida => context.cores.texto,
      EstadoOpcao.certa => context.cores.verdeCheio,
      EstadoOpcao.errada => Cor.perigo,
    };
    final cheia = fundo != null;
    // Sobre a cor do texto (escolhida) a letra inverte; sobre o verde e o
    // vermelho fica branca.
    final sobre = estado == EstadoOpcao.escolhida
        ? context.cores.sobreTexto
        : CorExtra.branco;
    final corLetra = cheia ? sobre : context.cores.verde;
    final corTexto = cheia ? sobre : context.cores.texto;
    final marca = switch (estado) {
      EstadoOpcao.certa => Icones.certo,
      EstadoOpcao.errada => Icones.fechar,
      _ => null,
    };
    final linha = Container(
      constraints: const BoxConstraints(minHeight: Altura.linha - 2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(_raio),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _larguraLetra,
            child: Text(
              letra,
              style: context.letra.botao.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: corLetra,
              ),
            ),
          ),
          Expanded(
            child: Text(
              texto,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.letra.botao.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: corTexto,
              ),
            ),
          ),
          // O lugar da marca do outro, que fica por cima (não se apaga).
          if (junto != null) const SizedBox(width: 8 + tamanhoJunto),
          if (marca != null) ...[
            const SizedBox(width: 8),
            Icone(marca, cor: CorExtra.branco, tamanho: 22, espessura: 3),
          ],
        ],
      ),
    );
    return Tocavel(
      onTap: onTap,
      rotulo: _rotulo,
      child: switch (junto) {
        final junto? => Stack(
          alignment: Alignment.centerRight,
          children: [
            Opacity(opacity: apagada ? 0.45 : 1, child: linha),
            Padding(
              padding: EdgeInsets.only(right: marca == null ? 12 : 42),
              child: SizedBox.square(
                dimension: tamanhoJunto,
                child: ExcludeSemantics(child: junto.marca),
              ),
            ),
          ],
        ),
        null => Opacity(opacity: apagada ? 0.45 : 1, child: linha),
      },
    );
  }
}
