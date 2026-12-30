import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../denuncias/denunciar.dart';
import '../../disciplinas/data/repositorio_quiz.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
import '../../disciplinas/domain/ronda.dart';

/// «Rever as que falhei» (Marra, batalha): as [erradas] uma a uma, já
/// corrigidas e com a explicação. Não muda a nota; no fim, [onVoltar]
/// regressa ao resultado.
class CorpoRever extends ConsumerStatefulWidget {
  const CorpoRever({
    super.key,
    required this.erradas,
    required this.onVoltar,
    this.inicio = 0,
    this.imagem,
  });

  final List<RespostaDada> erradas;

  /// A primeira a mostrar (no Sozinho, a que se tocou na lista).
  final int inicio;

  /// O que se vê entre a pergunta e as respostas (a bandeira de «De que
  /// país é?»), se a pergunta o tiver.
  final Widget? Function(PerguntaQuiz pergunta)? imagem;
  final VoidCallback onVoltar;

  @override
  ConsumerState<CorpoRever> createState() => _EstadoCorpoRever();
}

class _EstadoCorpoRever extends ConsumerState<CorpoRever> {
  late var _indice = widget.inicio;

  static const _margem = 20.0;

  static TextStyle _contador(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    color: context.cores.texto,
  );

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

  void _voltar() => widget.onVoltar();

  @override
  Widget build(BuildContext context) {
    final erradas = widget.erradas;
    final indice = _indice.clamp(0, erradas.length - 1);
    final RespostaDada(:pergunta, :correcao) = erradas[indice];
    final ultima = indice == erradas.length - 1;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, right: _margem),
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    BotaoIcone(
                      icone: Icones.fechar,
                      rotulo: 'Voltar ao resultado',
                      onTap: _voltar,
                    ),
                    const Spacer(),
                    Text(
                      '${indice + 1} de ${erradas.length}',
                      style: _contador(context),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(_margem, 22, _margem, 24),
                child: Column(
                  key: ValueKey(pergunta.id),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      erradas.length == 1
                          ? 'A que falhaste'
                          : 'As que falhaste',
                      style: _contexto(context),
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(
                        pergunta.enunciado,
                        style: _pergunta(context),
                      ),
                    ),
                    if (widget.imagem?.call(pergunta) case final imagem?) ...[
                      const SizedBox(height: 20),
                      imagem,
                    ],
                    const SizedBox(height: 28),
                    Respostas(
                      opcoes: pergunta.opcoes,
                      estados: [
                        for (var i = 0; i < pergunta.opcoes.length; i++)
                          i == correcao.indiceCerto
                              ? EstadoOpcao.certa
                              : i == correcao.escolhida
                              ? EstadoOpcao.errada
                              : EstadoOpcao.normal,
                      ],
                      onEscolher: null,
                    ),
                  ],
                ),
              ),
            ),
            PainelCorreccao(
              key: ValueKey('rever-${pergunta.id}'),
              certa: false,
              titulo:
                  'Era ${correcao.indiceCerto < pergunta.opcoes.length ? pergunta.opcoes[correcao.indiceCerto] : ''}.',
              texto: correcao.explicacao ?? '',
              botao: ultima ? 'Voltar ao resultado' : 'Próxima',
              onBotao: ultima
                  ? _voltar
                  : () => setState(() => _indice = indice + 1),
              onErro: () => denunciarPergunta(
                context,
                ref,
                idPergunta: pergunta.id,
                enunciado: pergunta.enunciado,
                onOfensiva: () =>
                    ref.read(repositorioQuizProvider).esconder(pergunta.id),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
