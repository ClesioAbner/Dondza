import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../salas/data/repositorio_salas.dart';
import '../salas/domain/sala.dart';
import 'controlador_atividade.dart';
import 'data/repositorio_duelos.dart';
import 'domain/duelo.dart';
import 'widgets/folha_treino.dart';
import 'widgets/sala_com_codigo.dart';
import 'widgets/ultima_batalha.dart';

/// A aba Jogar (`actualizacao-fluxo → 6-jogar`): a última batalha em
/// grande com a desforra, a sala da turma (criar ou entrar com o código),
/// praticar sozinho com 5, 10 ou 20 perguntas e o Duelo de bandeiras.
class EcraJogar extends ConsumerStatefulWidget {
  const EcraJogar({super.key});

  @override
  ConsumerState<EcraJogar> createState() => _EstadoJogar();
}

class _EstadoJogar extends ConsumerState<EcraJogar> {
  /// Quanto tempo o aviso do fim do treino fica à vista.
  static const duracaoAviso = Duration(seconds: 3);

  final _codigo = TextEditingController();
  String? _erroCodigo;
  Timer? _fimAviso;

  @override
  void dispose() {
    _fimAviso?.cancel();
    _codigo.dispose();
    super.dispose();
  }

  /// [quantidade] → «Começar treino» → o treino. Ao voltar, o aviso
  /// «Treino guardado» (se chegou ao fim) fica uns segundos.
  Future<void> _treinar(int quantidade) async {
    final pedido = await abrirFolhaTreino(context, quantidade: quantidade);
    if (pedido == null || !mounted) return;
    await context.push<void>(
      Rotas.treino(pedido.disciplina, pedido.quantidade),
    );
    if (!mounted || ref.read(avisoJogarProvider) == null) return;
    _fimAviso?.cancel();
    _fimAviso = Timer(duracaoAviso, () {
      if (mounted) ref.read(avisoJogarProvider.notifier).limpar();
    });
  }

  /// Os 6 dígitos: entra na sala e abre a sala de espera.
  Future<void> _entrar(String codigo) async {
    setState(() => _erroCodigo = null);
    try {
      final sala = await ref.read(repositorioSalasProvider).entrar(codigo);
      if (!mounted) return;
      _codigo.clear();
      FocusScope.of(context).unfocus();
      await context.push<void>(Rotas.sala(sala.codigo));
    } on SalaNaoEncontrada {
      if (mounted) {
        setState(() => _erroCodigo = 'Não há nenhuma sala com este código.');
      }
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    }
  }

  /// A desforra contra a mesma pessoa, ou a primeira batalha.
  void _desforra(BatalhaPassada? batalha) => batalha == null
      ? context.push(Rotas.batalhas)
      : context.push(
          Rotas.procurar(batalha.disciplina, contra: batalha.adversario.id),
        );

  /// As Dúvidas ainda não têm desenho no fluxo novo.
  void _duvidas() => avisarFalha(context, 'As Dúvidas chegam em breve.');

  @override
  Widget build(BuildContext context) {
    final aviso = ref.watch(avisoJogarProvider);
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.abas,
                    4,
                    Margem.abas,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(child: TituloAba('Jogar')),
                          _Ligacao('Tirar dúvidas', onTap: _duvidas),
                        ],
                      ),
                      _Batalha(onDesforra: _desforra),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SalaComCodigo(
                  codigo: _codigo,
                  erro: _erroCodigo,
                  onCriar: () => context.push(Rotas.criarSala),
                  onCodigo: _entrar,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.abas,
                    20,
                    Margem.abas,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PraticarSozinho(onEscolher: _treinar),
                      const SizedBox(height: 18),
                      _DueloBandeiras(
                        onTap: () => context.push(Rotas.bandeiras),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (aviso != null)
            Positioned(
              left: Margem.ecra,
              right: Margem.ecra,
              bottom: 12,
              child: AvisoFeito(aviso)
                  .entrar(context, atraso: const Duration(milliseconds: 300)),
            ),
        ],
      ),
    );
  }
}

/// A última batalha e o botão da desforra, com os estados a carregar e
/// erro.
class _Batalha extends ConsumerWidget {
  const _Batalha({required this.onDesforra});

  final ValueChanged<BatalhaPassada?> onDesforra;

  /// O placar, o espaço e o botão.
  static const _altura = UltimaBatalha.altura + 12 + Altura.botao;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ultimas = ref.watch(ultimasBatalhasProvider);
    if (ultimas.hasError) {
      return SizedBox(
        height: _altura + 40,
        child: ErroCarregar(
          onTentar: () => ref.invalidate(ultimasBatalhasProvider),
        ),
      );
    }
    final lista = ultimas.value;
    if (lista == null) {
      return const SizedBox(height: _altura, child: ACarregar());
    }
    final ultima = lista.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UltimaBatalha(
          batalha: ultima,
          onTap: () => context.push(Rotas.batalhas),
        ),
        const SizedBox(height: 12),
        Botao(
          textoDesforra(ultima),
          relevo: true,
          onTap: () => onDesforra(ultima),
        ),
      ],
    );
  }
}

/// «Praticar sozinho»: quantas perguntas, em três cartões brancos.
class _PraticarSozinho extends StatelessWidget {
  const _PraticarSozinho({required this.onEscolher});

  final ValueChanged<int> onEscolher;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Praticar sozinho',
                  style: Letra.tituloAba.copyWith(
                    fontSize: 23,
                    letterSpacing: -0.8,
                  ),
                ),
              ),
            ),
            Text(
              'Quantas perguntas?',
              style: Letra.corpo.copyWith(color: Cor.textoSecundario),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 8,
          children: [
            for (final n in quantidadesTreino)
              Expanded(
                child: Tocavel(
                  rotulo: 'Praticar sozinho, $n perguntas',
                  onTap: () => onEscolher(n),
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: CorExtra.branco,
                      borderRadius: BorderRadius.circular(Raio.botao),
                      boxShadow: Sombra.suave,
                    ),
                    child: Text(
                      '$n',
                      style: Letra.tituloAba.copyWith(
                        fontSize: 27,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// «Duelo de bandeiras», com três bandeiras à direita.
class _DueloBandeiras extends StatelessWidget {
  const _DueloBandeiras({required this.onTap});

  final VoidCallback onTap;

  /// Moçambique, Brasil, África do Sul.
  static const _bandeiras = ['mz', 'br', 'za'];

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Duelo de bandeiras',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Altura.toque),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Duelo de bandeiras',
                style: Letra.tituloAba.copyWith(
                  fontSize: 20,
                  letterSpacing: -0.6,
                ),
              ),
            ),
            for (final (i, codigo) in _bandeiras.indexed) ...[
              if (i > 0) const SizedBox(width: 3),
              Bandeira(
                codigo,
                largura: 40,
                altura: 29,
                raio: 4,
                anel: Bandeira.contornoFino,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Uma ligação verde no topo («Tirar dúvidas»), com 48 de alvo.
class _Ligacao extends StatelessWidget {
  const _Ligacao(this.texto, {required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Altura.toque),
        child: Center(
          widthFactor: 1,
          child: Text(
            texto,
            style: Letra.tituloCartao.copyWith(fontSize: 17, color: Cor.verde),
          ),
        ),
      ),
    );
  }
}
