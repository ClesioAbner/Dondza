import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../denuncias/denunciar.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/ronda.dart';
import 'widgets/pecas_fim.dart';

/// «Rever as que falhei»: as perguntas que falhou na última Marra, uma a
/// uma, já corrigidas e com a explicação. Não muda a nota; no fim volta ao
/// resultado.
class EcraRever extends ConsumerStatefulWidget {
  const EcraRever({super.key, required this.disciplina});

  final String disciplina;

  @override
  ConsumerState<EcraRever> createState() => _EstadoRever();
}

class _EstadoRever extends ConsumerState<EcraRever> {
  var _indice = 0;

  static const _margem = 20.0;

  static const _contador = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    color: Cor.texto,
  );

  static const _contexto = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: Letra.alturaNormal,
    color: Cor.textoSecundario,
  );

  static const _pergunta = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -1.2,
    color: Cor.texto,
  );

  void _voltar() => context.voltarOuIr(Rotas.resultadoLicao(widget.disciplina));

  @override
  Widget build(BuildContext context) {
    final fim = fimDe(ref, widget.disciplina);
    if (fim == null || fim.erradas.isEmpty) {
      return SemLicao(disciplina: widget.disciplina);
    }
    final erradas = fim.erradas;
    final indice = _indice.clamp(0, erradas.length - 1);
    final RespostaDada(:pergunta, :correcao) = erradas[indice];
    final ultima = indice == erradas.length - 1;
    return Scaffold(
      backgroundColor: Cor.fundo,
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
                      style: _contador,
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
                      style: _contexto,
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(pergunta.enunciado, style: _pergunta),
                    ),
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
