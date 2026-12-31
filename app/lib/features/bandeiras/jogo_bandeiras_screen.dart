import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../caminho/widgets/corpo_rever.dart';
import '../disciplinas/domain/pergunta_quiz.dart';
import '../jogar/domain/jogador.dart';
import '../jogar/widgets/avatar_jogador.dart';
import '../jogar/widgets/relogio_pergunta.dart';
import '../jogar/widgets/topo_batalha.dart';
import 'controlador_bandeiras.dart';
import 'domain/bandeiras.dart';
import 'widgets/corpo_bandeira.dart';
import 'widgets/resultado_bandeiras.dart';

/// Um jogo das Bandeiras no telemóvel, sem internet: sozinho (`3-sozinho`,
/// tocar responde e a folha de baixo diz se está certa) ou contra o Dondo
/// (`2-contra-o-dondo`, o ecrã da batalha, com a cara dele na resposta que
/// escolheu). Sair a meio não conta, sem perguntar nada. No fim, o
/// resultado e a revisão das que falhou.
class EcraJogoBandeiras extends ConsumerStatefulWidget {
  const EcraJogoBandeiras({super.key, required this.modo});

  final ModoBandeiras modo;

  @override
  ConsumerState<EcraJogoBandeiras> createState() => _EstadoJogoBandeiras();
}

class _EstadoJogoBandeiras extends ConsumerState<EcraJogoBandeiras>
    with RelogioPergunta<EcraJogoBandeiras> {
  /// A revisão das que falhou está aberta.
  var _aRever = false;

  ControladorBandeiras get _controlador =>
      ref.read(controladorBandeirasProvider(widget.modo).notifier);

  void _sair() {
    pararRelogio();
    context.voltarOuIr(Rotas.bandeiras);
  }

  void _responder(int opcao) {
    HapticFeedback.selectionClick();
    _controlador.responder(opcao);
  }

  @override
  Widget build(BuildContext context) {
    final jogo = ref.watch(controladorBandeirasProvider(widget.modo));
    return switch (jogo) {
      AsyncData(:final value) when value.terminada => _fim(value),
      AsyncData(:final value) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (saiu, _) {
          if (!saiu) _sair();
        },
        child: value.contraDondo ? _batalha(value) : _sozinho(value),
      ),
      AsyncError() => Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: ErroCarregar(
            onTentar: () =>
                ref.invalidate(controladorBandeirasProvider(widget.modo)),
          ),
        ),
      ),
      _ => Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: EsqueletoPergunta(
            onSair: _sair,
            respostas: FormaRespostas.grelha,
            comBotao: false,
          ),
        ),
      ),
    };
  }

  /// Sozinho: os ecrãs da Marra, sem relógio.
  Widget _sozinho(JogoBandeiras jogo) {
    final atual = jogo.atual;
    final pergunta = atual.pergunta;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 20),
              child: TopoMarra(
                marcas: [
                  for (var i = 0; i < jogo.total; i++)
                    if (i < jogo.respostas.length)
                      jogo.marcasTu[i]
                          ? MarcaPergunta.certa
                          : MarcaPergunta.errada
                    else if (i == jogo.indice)
                      MarcaPergunta.actual
                    else
                      MarcaPergunta.porFazer,
                ],
                numero: jogo.indice + 1,
                onSair: _sair,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                child: Column(
                  key: ValueKey(pergunta.id),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Bandeiras', style: _Estilos.contexto(context)),
                    const SizedBox(height: 2),
                    TituloBandeira(pergunta),
                    const SizedBox(height: 24),
                    CorpoBandeira(
                      pergunta: pergunta,
                      estadoDe: jogo.estadoDe,
                      larguraBandeira: CorpoBandeira.larguraSozinho,
                      onEscolher: jogo.revelada ? null : _responder,
                    ),
                  ],
                ),
              ),
            ),
            if (jogo.revelada)
              _Correccao(
                key: ValueKey('correccao-${pergunta.id}'),
                pergunta: atual,
                escolhida: jogo.escolhida,
                onSeguinte: _controlador.seguinte,
              ),
          ],
        ),
      ),
    );
  }

  /// Contra o Dondo: o ecrã da batalha, 15 segundos por bandeira.
  Widget _batalha(JogoBandeiras jogo) {
    acertarRelogio(
      pergunta: '${jogo.indice}',
      parado: jogo.aEsperar || jogo.revelada,
      segundos: RegrasBandeiras.segundos,
      esgotar: _controlador.esgotar,
    );
    final pergunta = jogo.atual.pergunta;
    final dondo = jogo.escolhaDondo;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
              child: TopoBatalha(
                esquerda: (
                  jogador: Jogador.tu,
                  pontos: jogo.pontosTu,
                  legenda: 'Tu',
                ),
                direita: (
                  jogador: Jogador.dondo,
                  pontos: jogo.pontosDondo,
                  legenda: 'Dondo',
                ),
                segundos: restantes,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  key: ValueKey(pergunta.id),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Bandeira ${jogo.indice + 1} de ${jogo.total}',
                      style: _Estilos.contexto(context),
                    ),
                    const SizedBox(height: 4),
                    TituloBandeira(pergunta),
                    const SizedBox(height: 20),
                    CorpoBandeira(
                      pergunta: pergunta,
                      estadoDe: jogo.estadoDe,
                      onEscolher: jogo.aEsperar || jogo.revelada
                          ? null
                          : _responder,
                      junto: {
                        ?dondo: (
                          marca: const AvatarJogador(
                            Jogador.dondo,
                            tamanho: 30,
                          ),
                          texto: 'o Dondo escolheu esta',
                        ),
                      },
                    ),
                    const SizedBox(height: 24),
                    if (jogo.aEsperar)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          jogo.esgotada
                              ? 'O tempo acabou.'
                              : 'À espera do Dondo...',
                          textAlign: TextAlign.center,
                          style: context.letra.corpo.copyWith(
                            fontSize: 18,
                            color: jogo.esgotada
                                ? Cor.perigo
                                : context.cores.textoSecundario,
                          ),
                        ),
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

  /// O resultado, ou a revisão das que falhou.
  Widget _fim(JogoBandeiras jogo) {
    pararRelogio();
    void voltar() => context.voltarOuIr(Rotas.bandeiras);
    void outraVez() {
      setState(() => _aRever = false);
      _controlador.jogarOutraVez();
    }

    final erradas = jogo.erradas;
    if (_aRever && erradas.isNotEmpty) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (saiu, _) {
          if (!saiu) setState(() => _aRever = false);
        },
        child: CorpoRever(
          erradas: erradas,
          onVoltar: () => setState(() => _aRever = false),
          imagem: (pergunta) => switch (pergunta.imagem) {
            final imagem? => Center(
              child: Bandeira(
                imagem,
                largura: CorpoBandeira.larguraSozinho,
                altura: CorpoBandeira.larguraSozinho * 3 / 4,
                raio: 14,
                anel: Bandeira.contornoFino,
              ),
            ),
            null => null,
          },
        ),
      );
    }
    if (jogo.contraDondo) {
      return ResultadoBandeirasDondo(
        jogo: jogo,
        onJogarOutraVez: outraVez,
        onRever: () => setState(() => _aRever = true),
        onVoltar: voltar,
      );
    }
    return ResultadoBandeirasSozinho(
      jogo: jogo,
      onJogarOutraVez: outraVez,
      onVoltar: voltar,
    );
  }
}

abstract final class _Estilos {
  static TextStyle contexto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: Letra.alturaNormal,
    color: context.cores.textoSecundario,
  );
}

/// A folha de baixo do Sozinho: certa ou errada e «Próxima».
class _Correccao extends StatelessWidget {
  const _Correccao({
    super.key,
    required this.pergunta,
    required this.escolhida,
    required this.onSeguinte,
  });

  final PerguntaComCerta pergunta;
  final int? escolhida;
  final VoidCallback onSeguinte;

  @override
  Widget build(BuildContext context) {
    final tocou = escolhida;
    final certa = tocou == pergunta.certa;
    final deCerta = pergunta.de[pergunta.certa];
    final tocar = pergunta.pergunta.forma == FormaPergunta.escolherImagem;
    final (titulo, texto) = switch ((certa, tocar)) {
      (true, _) => ('Certa.', 'É a bandeira $deCerta.'),
      (false, true) when tocou != null => (
        'Essa é ${pergunta.de[tocou]}.',
        'A $deCerta é a que tem o visto. Volta a aparecer noutro jogo.',
      ),
      _ => (
        'Era ${pergunta.pergunta.opcoes[pergunta.certa]}.',
        'Volta a aparecer noutro jogo.',
      ),
    };
    return PainelCorreccao(
      certa: certa,
      titulo: titulo,
      texto: texto,
      botao: certa ? 'Próxima' : 'Percebi, próxima',
      onBotao: onSeguinte,
    );
  }
}
