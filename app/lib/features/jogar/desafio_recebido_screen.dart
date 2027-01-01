import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import 'controlador_duelo.dart';
import 'data/repositorio_amigos.dart';
import 'domain/duelo.dart';
import 'domain/entre_nos.dart';
import 'widgets/avatar_jogador.dart';

/// Desafio recebido (`2-desafio-recebido`): abre pela notificação e por
/// cima de Jogar, enquanto houver um desafio por responder. O cabeçalho
/// verde com os dois e a frase dele, «Entre vocês» (só se já jogaram),
/// «10 perguntas misturadas» e até quando o desafio espera. «Aceitar»
/// começa as mesmas 10 perguntas; «Agora não» recusa sem avisar o outro;
/// o × fecha sem responder.
class EcraDesafioRecebido extends ConsumerStatefulWidget {
  const EcraDesafioRecebido({super.key, required this.id});

  final String id;

  @override
  ConsumerState<EcraDesafioRecebido> createState() => _EstadoRecebido();
}

class _EstadoRecebido extends ConsumerState<EcraDesafioRecebido> {
  var _aResponder = false;

  void _fechar() => context.voltarOuIr(Rotas.jogar);

  Future<void> _aceitar(Desafio desafio) async {
    setState(() => _aResponder = true);
    try {
      final pronto = await ref
          .read(controladorDueloProvider.notifier)
          .comecarDesafio(desafio);
      if (!mounted) return;
      if (pronto) {
        context.go(Rotas.duelo);
      } else {
        setState(() => _aResponder = false);
      }
    } on Object {
      _falhou();
    }
  }

  Future<void> _recusar(Desafio desafio) async {
    setState(() => _aResponder = true);
    try {
      await ref.read(repositorioAmigosProvider).recusar(desafio.id);
      ref.invalidate(desafiosRecebidosProvider);
      if (mounted) _fechar();
    } on Object {
      _falhou();
    }
  }

  void _falhou() {
    if (!mounted) return;
    setState(() => _aResponder = false);
    avisarFalha(context, 'Sem internet. Tenta outra vez.');
  }

  /// O avatar de quem desafia (no esqueleto).
  static const _avatar = 104.0;

  @override
  Widget build(BuildContext context) {
    final recebidos = ref.watch(desafiosRecebidosProvider);
    final desafio = recebidos.value
        ?.where((d) => d.id == widget.id)
        .firstOrNull;
    if (recebidos.hasError) {
      return EcraPasso(
        onVoltar: _fechar,
        iconeTopo: Icones.fechar,
        rotuloTopo: 'Fechar',
        filhos: [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(desafiosRecebidosProvider),
            ),
          ),
        ],
      );
    }
    if (desafio == null && recebidos.isLoading) {
      // A carregar: o avatar, o nome, a frase e os botões em cinzento.
      return ZonaEsqueleto(
        child: EcraPasso(
          onVoltar: _fechar,
          iconeTopo: Icones.fechar,
          rotuloTopo: 'Fechar',
          filhos: const [
            SizedBox(height: 66),
            Center(child: Esqueleto.circulo(_avatar)),
            SizedBox(height: 30),
            Center(child: Esqueleto.linha(largura: 150, altura: 32)),
            SizedBox(height: 10),
            Center(child: Esqueleto.linha(largura: 190, altura: 32)),
            SizedBox(height: 22),
            Center(child: Esqueleto.linha(largura: 220, altura: 18)),
            SizedBox(height: 18),
            Center(child: Esqueleto.linha(largura: 180)),
            SizedBox(height: 8),
            Center(child: Esqueleto.linha(largura: 150)),
            Spacer(),
          ],
          rodape: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Esqueleto.botao(),
              SizedBox(height: 6),
              SizedBox(
                height: Altura.toque,
                child: Center(child: Esqueleto.linha(largura: 90)),
              ),
            ],
          ),
        ),
      );
    }
    if (desafio == null) {
      return EcraPasso(
        onVoltar: _fechar,
        iconeTopo: Icones.fechar,
        rotuloTopo: 'Fechar',
        filhos: const [
          Spacer(),
          TituloEcra('Este desafio já acabou', centrado: true),
          SizedBox(height: 8),
          SubtituloEcra(
            'Passaram as 24 horas ou já respondeste.',
            centrado: true,
          ),
          Spacer(),
        ],
        rodape: Botao('Voltar a Jogar', onTap: () => context.go(Rotas.jogar)),
      );
    }

    final agora = ref.watch(relogioProvider)();
    final entre = ref.watch(entreNosProvider(desafio.amigo.id)).value;
    return PaginaAviso(
      topo: _Cabeca(desafio: desafio, onFechar: _fechar),
      filhos: [
        if (entre != null && !entre.vazio) ...[
          const SizedBox(height: 24),
          _EntreVos(entre: entre, nome: desafio.amigo.nome, agora: agora),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '${RegrasDuelo.perguntas} perguntas misturadas. '
            'Tens até ${RegrasDesafio.prazo(desafio.prazo, agora)}.',
            style: context.letra.corpo.copyWith(fontSize: 17, height: 1.4),
          ),
        ),
      ],
      principal: Botao(
        'Aceitar',
        onTap: _aResponder ? null : () => _aceitar(desafio),
      ),
      segundo: Botao.texto(
        'Agora não',
        onTap: _aResponder ? null : () => _recusar(desafio),
      ),
    );
  }
}

/// O cabeçalho verde: «Nelson desafiou-te», os dois avatares com «contra»
/// e a frase dele num balão branco.
class _Cabeca extends StatelessWidget {
  const _Cabeca({required this.desafio, required this.onFechar});

  final Desafio desafio;
  final VoidCallback onFechar;

  static const _avatar = 104.0;

  @override
  Widget build(BuildContext context) {
    final nome = desafio.amigo.nome;
    final branco = context.letra.pergunta.copyWith(color: CorExtra.branco);
    return Container(
      decoration: BoxDecoration(
        color: context.cores.cartaoVerde,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(Raio.cartaoGrande),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        Margem.ecra,
        MediaQuery.paddingOf(context).top,
        Margem.ecra,
        32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Topo(
            onVoltar: onFechar,
            icone: Icones.fechar,
            rotulo: 'Fechar',
            corIcone: CorExtra.branco,
          ),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              '$nome desafiou-te',
              textAlign: TextAlign.center,
              style: branco.copyWith(
                fontSize: 34,
                height: 1.1,
                letterSpacing: -1.2,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _Lado(
                  jogador: desafio.amigo,
                  nome: nome,
                  tamanho: _avatar,
                ),
              ),
              Text(
                'contra',
                style: branco.copyWith(
                  fontSize: 26,
                  color: CorExtra.gizLaranja,
                ),
              ),
              const Expanded(
                child: _Lado(jogador: Jogador.tu, nome: 'Tu', tamanho: _avatar),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: CorExtra.branco,
                borderRadius: BorderRadius.circular(Raio.pilula),
              ),
              child: Text(
                desafio.frase,
                textAlign: TextAlign.center,
                style: context.letra.titulo.copyWith(
                  fontSize: 20,
                  color: CoresDondza.claro.texto,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Um dos dois: o avatar com um anel e o nome por baixo.
class _Lado extends StatelessWidget {
  const _Lado({
    required this.jogador,
    required this.nome,
    required this.tamanho,
  });

  final Jogador jogador;
  final String nome;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: const BoxDecoration(
            color: CorExtra.brancoTrilho,
            shape: BoxShape.circle,
          ),
          child: AvatarJogador(jogador, tamanho: tamanho),
        ),
        const SizedBox(height: 8),
        Text(
          nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.letra.titulo.copyWith(
            fontSize: 22,
            color: CorExtra.branco,
          ),
        ),
      ],
    );
  }
}

/// «Entre vocês, 7 batalhas»: as vitórias de cada um numa barra e a última.
class _EntreVos extends StatelessWidget {
  const _EntreVos({
    required this.entre,
    required this.nome,
    required this.agora,
  });

  final EntreNos entre;
  final String nome;
  final DateTime agora;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final forte = context.letra.tituloCartao.copyWith(fontSize: 19);
    final ultima = entre.ultima;
    final resultado = entre.resultadoUltima(nome);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Entre vocês',
                  style: context.letra.titulo.copyWith(fontSize: 20),
                ),
              ),
            ),
            Text(
              entre.textoBatalhas,
              style: context.letra.corpo.copyWith(fontSize: 17),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: cores.cartao,
            borderRadius: BorderRadius.circular(Raio.cartaoGrande),
            border: Border.all(color: cores.contornoBloco),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '$nome, ${entre.ganhasEle}',
                              style: forte,
                            ),
                          ),
                          Text('Tu, ${entre.ganhasTu}', style: forte),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _Barra(ele: entre.ganhasEle, tu: entre.ganhasTu),
                    ],
                  ),
                ),
              ),
              if (ultima != null && resultado != null) ...[
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  color: cores.separador,
                ),
                MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _quando(ultima.quando),
                            style: forte.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          resultado,
                          style: forte.copyWith(color: cores.textoSecundario),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// «Hoje», «Ontem», «Há 3 dias».
  String _quando(DateTime quando) {
    final dias = diaDe(agora).difference(diaDe(quando)).inDays;
    return switch (dias) {
      <= 0 => 'Hoje',
      1 => 'Ontem',
      _ => 'Há $dias dias',
    };
  }
}

/// As vitórias dele (laranja) e as tuas (verde), lado a lado.
class _Barra extends StatelessWidget {
  const _Barra({required this.ele, required this.tu});

  final int ele;
  final int tu;

  @override
  Widget build(BuildContext context) {
    Widget parte(int n, Color cor) => Expanded(
      flex: n,
      child: Container(
        height: 10,
        decoration: BoxDecoration(
          color: cor,
          borderRadius: BorderRadius.circular(Raio.pilula),
        ),
      ),
    );
    return ExcludeSemantics(
      child: Row(
        children: [
          if (ele > 0) parte(ele, Cor.laranja),
          if (ele > 0 && tu > 0) const SizedBox(width: 4),
          if (tu > 0) parte(tu, context.cores.verde),
          if (ele == 0 && tu == 0) parte(1, context.cores.apagado),
        ],
      ),
    );
  }
}
