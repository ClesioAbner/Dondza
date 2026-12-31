import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/tentativa.dart';
import 'desenhos_aquecimento.dart';
import 'miolo_aquecimento.dart';
import 'opcoes_aquecimento.dart';

/// O cartão da pergunta de aquecimento: o fundo do [visual], o desenho, o
/// aviso (a explicação ou «Quase!») e as opções. Com vários [temas]
/// (Português), leva separadores em cima, como as abas de um caderno.
class CartaoAquecimento extends StatelessWidget {
  const CartaoAquecimento({
    super.key,
    required this.visual,
    required this.tentativa,
    required this.miolo,
    required this.onEscolher,
    this.temas = const [],
    this.tema = 0,
    this.onTema,
  });

  final Visual visual;
  final Tentativa tentativa;
  final Widget miolo;
  final ValueChanged<int> onEscolher;

  /// Os nomes dos temas; vazio quando a disciplina só tem uma pergunta.
  final List<String> temas;
  final int tema;
  final ValueChanged<int>? onTema;

  static const _raio = Radius.circular(24);

  @override
  Widget build(BuildContext context) {
    final comAbas = temas.length > 1;
    final pautada = visual == Visual.cadernoLinhas;
    final escuro = visual.escuro;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (comAbas)
          _Abas(
            temas: temas,
            actual: tema,
            fundo: visual.fundo(context.cores),
            onTema: onTema,
          ),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: visual.fundo(context.cores),
              borderRadius: comAbas
                  ? const BorderRadius.vertical(bottom: _raio)
                  : const BorderRadius.all(_raio),
              boxShadow: Sombra.cartao,
            ),
            child: ClipRRect(
              borderRadius: comAbas
                  ? const BorderRadius.vertical(bottom: _raio)
                  : const BorderRadius.all(_raio),
              child: CustomPaint(
                painter: visual.padrao(context.cores),
                child: Padding(
                  // A folha pautada não tem margem em cima: as linhas da
                  // letra assentam nas da folha.
                  padding: EdgeInsets.fromLTRB(
                    18,
                    pautada ? 0 : 20,
                    pautada ? 12 : 18,
                    15,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: miolo),
                      _Aviso(tentativa, escuro: escuro),
                      Padding(
                        padding: EdgeInsets.only(
                          left: pautada ? FolhaPautada.margem : 0,
                        ),
                        child: OpcoesAquecimento(
                          tentativa: tentativa,
                          escuro: escuro,
                          onEscolher: onEscolher,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A explicação, a verde, quando acerta; «Quase!», a vermelho, quando
/// erra. O leitor de ecrã lê-o logo que aparece.
class _Aviso extends StatelessWidget {
  const _Aviso(this.tentativa, {required this.escuro});

  final Tentativa tentativa;
  final bool escuro;

  static const quase = 'Quase! Olha outra vez para o quadro.';

  @override
  Widget build(BuildContext context) {
    if (!tentativa.respondeu) return const SizedBox.shrink();
    final certa = tentativa.acertou;
    final cor = switch ((certa, escuro)) {
      (true, false) => context.cores.verdeCheio,
      (true, true) => CorExtra.certoNoite,
      (false, false) => context.cores.erro,
      (false, true) => context.cores.perigoFundo,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Semantics(
        liveRegion: true,
        child: Text(
          certa ? tentativa.pergunta.explicacao : quase,
          style: TextStyle(
            fontFamily: Letra.familia,
            fontSize: certa ? 16 : 17,
            fontWeight: FontWeight.w700,
            height: 1.25,
            color: cor,
          ),
        ),
      ),
    );
  }
}

/// Os separadores dos temas: o escolhido da cor do cartão, os outros menta.
class _Abas extends StatelessWidget {
  const _Abas({
    required this.temas,
    required this.actual,
    required this.fundo,
    required this.onTema,
  });

  final List<String> temas;
  final int actual;
  final Color fundo;
  final ValueChanged<int>? onTema;

  static const _entre = 4.0;

  @override
  Widget build(BuildContext context) {
    final onTema = this.onTema;
    return Row(
      children: [
        for (var i = 0; i < temas.length; i++) ...[
          if (i > 0) const SizedBox(width: _entre),
          Expanded(
            child: Tocavel(
              rotulo: temas[i],
              escolhido: i == actual,
              onTap: onTema == null ? null : () => onTema(i),
              child: Container(
                height: Altura.toque,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == actual ? fundo : context.cores.menta,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    temas[i],
                    maxLines: 1,
                    style: context.letra.botao.copyWith(
                      fontSize: 15,
                      color: i == actual
                          ? context.cores.texto
                          : context.cores.textoSecundario,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
