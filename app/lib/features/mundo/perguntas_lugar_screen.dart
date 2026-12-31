import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_lugar.dart';
import 'controlador_mundo.dart';
import 'domain/sessao_lugar.dart';
import 'domain/volta.dart';
import 'widgets/botao_dica.dart';
import 'widgets/fim_lugar.dart';
import 'widgets/pergunta_lugar.dart';

/// As perguntas de um lugar (`3-pergunta-…`, `4-certa`,
/// `4-pergunta-com-dica`) e o que vem no fim: «Faltam 2.» (as erradas
/// voltam), o lugar feito ou, com a última pergunta da zona, o carimbo.
///
/// Só aparecem as que faltam; cada certa fica guardada logo, mesmo que saia
/// a meio.
class EcraPerguntasLugar extends ConsumerWidget {
  const EcraPerguntasLugar({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(controladorLugarProvider(id));
    final controlador = ref.read(controladorLugarProvider(id).notifier);
    void sair() => context.voltarOuIr(Rotas.lugar(id));

    return switch (estado) {
      AsyncData(:final value) => switch (value.sessao.fase) {
        FaseLugar.pergunta => _Pergunta(
          sessao: value.sessao,
          controlador: controlador,
          onSair: sair,
        ),
        FaseLugar.faltam => _Fim(
          (volta) => FaltamLugar(
            lugar: value.sessao.lugar,
            erradas: value.sessao.erradas,
            certas: value.sessao.total - value.sessao.erradas.length,
            total: value.sessao.total,
            volta: volta,
            onSair: sair,
            onOutraVez: controlador.outraVez,
          ),
        ),
        FaseLugar.feito => _Fim(
          (volta) => switch (value.carimbo) {
            final zona? => CarimbadoZona(
              zona: zona,
              volta: volta,
              onPassaporte: () => context.go(Rotas.passaporte),
            ),
            null => LugarFeito(
              lugar: value.sessao.lugar,
              volta: volta,
              onSair: () => context.go(Rotas.mundo),
              onSeguinte: (seguinte) => context.go(
                seguinte == null ? Rotas.mundo : Rotas.lugar(seguinte.id),
              ),
            ),
          },
        ),
      },
      AsyncError() => _Simples(
        child: ErroCarregar(
          onTentar: () => ref.invalidate(controladorLugarProvider(id)),
        ),
      ),
      _ => _Simples(
        child: EsqueletoPergunta(
          onSair: sair,
          respostas: FormaRespostas.grelha,
        ),
      ),
    };
  }
}

class _Simples extends StatelessWidget {
  const _Simples({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(child: child),
    );
  }
}

/// Um ecrã do fim, com a volta já guardada.
class _Fim extends ConsumerWidget {
  const _Fim(this.ecra);

  final Widget Function(VoltaAoMundo volta) ecra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider).value;
    // A volta já se leu para abrir o lugar: só falta num instante.
    if (volta == null) return const _Simples(child: SizedBox.shrink());
    return ecra(volta);
  }
}

class _Pergunta extends ConsumerStatefulWidget {
  const _Pergunta({
    required this.sessao,
    required this.controlador,
    required this.onSair,
  });

  final SessaoLugar sessao;
  final ControladorLugar controlador;
  final VoidCallback onSair;

  @override
  ConsumerState<_Pergunta> createState() => _EstadoPergunta();
}

class _EstadoPergunta extends ConsumerState<_Pergunta> {
  /// As perguntas em que se pediu a dica, nesta ida: só essas a mostram.
  final _comDica = <String>{};

  /// O × tem `margin-left: -12px`.
  static const _recuoSair = 12.0;

  void _pedirDica() {
    final pergunta = widget.sessao.atual;
    final dada = ref
        .read(dicasProvider.notifier)
        .pedir(pergunta.id, pergunta.dica);
    if (dada != null) setState(() => _comDica.add(pergunta.id));
  }

  @override
  Widget build(BuildContext context) {
    final sessao = widget.sessao;
    final pergunta = sessao.atual;
    final controlador = widget.controlador;
    final dicas = ref.watch(dicasProvider);
    final comDica = _comDica.contains(pergunta.id);

    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        bottom: !sessao.verificada,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra - _recuoSair,
                8,
                Margem.ecra,
                0,
              ),
              child: Row(
                children: [
                  BotaoIcone(
                    icone: Icones.fechar,
                    rotulo: 'Sair',
                    onTap: widget.onSair,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Tracos(
                      total: sessao.total,
                      atual: sessao.indice,
                      verificada: sessao.verificada,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (pergunta.dica.isNotEmpty)
                    BotaoDica(
                      restantes: dicas.restantes,
                      ativo: dicas.podePedir(pergunta.id),
                      onTap: _pedirDica,
                    ),
                ],
              ),
            ),
            Expanded(
              child: CorpoPerguntaLugar(
                // Uma pergunta nova recomeça as animações (a fotografia do lugar).
                key: ValueKey('${pergunta.id}-${sessao.indice}'),
                sessao: sessao,
                onEscolher: controlador.escolher,
                onProvincia: controlador.escolherProvincia,
                dica: comDica ? _Dica(pergunta.dica) : null,
              ),
            ),
            if (sessao.verificada)
              PainelCorreccao(
                certa: sessao.certa,
                titulo: sessao.certa
                    ? 'Certa.'
                    : 'Era ${pergunta.nomeDaCerta}.',
                destaque: pergunta.sabias == null ? null : 'Sabias?',
                texto: pergunta.sabias ?? '',
                botao: 'Próxima',
                onBotao: controlador.seguinte,
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  0,
                  Margem.ecra,
                  16,
                ),
                child: Botao(
                  'Confirmar',
                  onTap: sessao.podeConfirmar
                      ? () => controlador.confirmar().ignore()
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Um traço por pergunta: verde as respondidas, laranja a de agora,
/// cinzento as que faltam.
class _Tracos extends StatelessWidget {
  const _Tracos({
    required this.total,
    required this.atual,
    required this.verificada,
  });

  final int total;
  final int atual;
  final bool verificada;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Pergunta ${atual + 1} de $total',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: AnimatedContainer(
                duration: context.semMovimento
                    ? Duration.zero
                    : Movimento.transicao,
                height: 7,
                decoration: BoxDecoration(
                  color: switch (i) {
                    _ when i < atual || (i == atual && verificada) =>
                      context.cores.verdeCheio,
                    _ when i == atual => Cor.laranja,
                    _ => context.cores.linha,
                  },
                  borderRadius: BorderRadius.circular(Raio.pilula),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// O Dondo a acenar, com a dica no balão.
class _Dica extends StatelessWidget {
  const _Dica(this.texto);

  final String texto;

  static const _dondo = 104.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          const DondoReaccao(
            EstadoDondo.recebe,
            tamanho: _dondo,
            adormecerApos: null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Semantics(
              liveRegion: true,
              label: 'Dica: $texto',
              excludeSemantics: true,
              child: BalaoFala(texto),
            ),
          ),
        ],
      ),
    ).entrar(context);
  }
}
