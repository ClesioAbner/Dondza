import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../disciplinas/controlador_ronda.dart';
import '../disciplinas/domain/fonte_ronda.dart';
import '../disciplinas/domain/ronda.dart';
import '../disciplinas/widgets/accoes_ronda.dart';
import '../disciplinas/widgets/corpo_pergunta.dart';
import '../disciplinas/widgets/painel_resposta.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'widgets/botao_dica.dart';
import 'widgets/carimbado.dart';

/// As 5 perguntas de um lugar (`9-volta-ao-mundo/3-pergunta` e
/// `4-pergunta-com-dica`): o motor de quiz de sempre, com a fotografia e o
/// botão «Dica». No fim, o Carimbado.
class EcraPerguntasLugar extends ConsumerWidget {
  const EcraPerguntasLugar({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lugar = ref.watch(voltaProvider).value?.lugar(id);
    if (lugar == null) {
      return const Scaffold(
        backgroundColor: Cor.fundo,
        body: SafeArea(child: ACarregar()),
      );
    }
    return _Jogo(lugar);
  }
}

class _Jogo extends ConsumerWidget {
  const _Jogo(this.lugar);

  final Lugar lugar;

  FonteLugar get _fonte => FonteLugar(lugar);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fonte = _fonte;
    // Ao acabar a ronda, guarda o resultado uma só vez.
    ref.listen(controladorRondaProvider(fonte), (antes, depois) {
      final acabou = depois.value?.terminada ?? false;
      final jaAcabara = antes?.value?.terminada ?? false;
      if (acabou && !jaAcabara) {
        ref
            .read(voltaProvider.notifier)
            .registar(lugar, depois.value!.acertos)
            .ignore();
      }
    });
    final ronda = ref.watch(controladorRondaProvider(fonte));
    void sair() => context.voltarOuIr(Rotas.lugar(lugar.id));

    return switch (ronda) {
      AsyncData(:final value) when value.terminada => _Fim(
        lugar: lugar,
        ronda: value,
      ),
      AsyncData(:final value) => Scaffold(
        backgroundColor: Cor.fundo,
        body: SafeArea(
          child: _Pergunta(lugar: lugar, ronda: value, onSair: sair),
        ),
      ),
      AsyncError() => Scaffold(
        backgroundColor: Cor.fundo,
        body: SafeArea(
          child: ErroCarregar(
            onTentar: () => ref.invalidate(controladorRondaProvider(fonte)),
          ),
        ),
      ),
      _ => const Scaffold(
        backgroundColor: Cor.fundo,
        body: SafeArea(child: ACarregar()),
      ),
    };
  }
}

/// O Carimbado, com a volta já guardada.
class _Fim extends ConsumerWidget {
  const _Fim({required this.lugar, required this.ronda});

  final Lugar lugar;
  final Ronda ronda;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider).value;
    if (volta == null) {
      return const Scaffold(
        backgroundColor: Cor.fundo,
        body: SafeArea(child: ACarregar()),
      );
    }
    return Carimbado(
      lugar: lugar,
      certas: ronda.acertos,
      total: ronda.total,
      volta: volta,
    );
  }
}

class _Pergunta extends ConsumerStatefulWidget {
  const _Pergunta({
    required this.lugar,
    required this.ronda,
    required this.onSair,
  });

  final Lugar lugar;
  final Ronda ronda;
  final VoidCallback onSair;

  @override
  ConsumerState<_Pergunta> createState() => _EstadoPergunta();
}

class _EstadoPergunta extends ConsumerState<_Pergunta> {
  /// As perguntas em que se pediu a dica, nesta ronda: só essas a mostram.
  final _comDica = <String>{};

  /// O × tem `margin-left: -12px`.
  static const _recuoSair = 12.0;

  void _pedirDica() {
    final pergunta = widget.ronda.atual;
    final texto = pergunta.dica;
    if (texto == null) return;
    final dada = ref.read(dicasProvider.notifier).pedir(pergunta.id, texto);
    if (dada != null) setState(() => _comDica.add(pergunta.id));
  }

  @override
  Widget build(BuildContext context) {
    final ronda = widget.ronda;
    final pergunta = ronda.atual;
    final fonte = FonteLugar(widget.lugar);
    final controlador = ref.read(controladorRondaProvider(fonte).notifier);
    final dicas = ref.watch(dicasProvider);
    final dica = _comDica.contains(pergunta.id) ? pergunta.dica : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
                    feitas: ronda.respostas.length,
                    total: ronda.total,
                    numero: ronda.indice + 1,
                  ),
                ),
                const SizedBox(width: 12),
                if (pergunta.dica != null)
                  BotaoDica(
                    restantes: dicas.restantes,
                    ativo: dicas.podePedir(pergunta.id),
                    onTap: _pedirDica,
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: CorpoPergunta(
                pergunta: pergunta,
                estadoDe: ronda.estadoDe,
                onEscolher: ronda.verificada ? null : controlador.escolher,
                depoisDaImagem: dica == null ? null : _Dica(dica),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PainelResposta(ronda: ronda),
                if (ronda.verificada)
                  Botao('Continuar', relevo: true, onTap: controlador.seguinte)
                else
                  Botao(
                    'Verificar',
                    relevo: true,
                    onTap: ronda.escolhida == null
                        ? null
                        : () => verificarComAviso(context, controlador),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Um traço por pergunta, laranja nas já respondidas.
class _Tracos extends StatelessWidget {
  const _Tracos({
    required this.feitas,
    required this.total,
    required this.numero,
  });

  final int feitas;
  final int total;
  final int numero;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Pergunta $numero de $total',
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
                  color: i < feitas ? Cor.laranja : Cor.linha,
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

  static const _dondo = 112.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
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
