import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../progresso/controlador_registo.dart';
import 'controlador_atividade.dart';
import 'widgets/cartao_modo.dart';
import 'widgets/folha_treino.dart';
import 'widgets/linha_atividade.dart';

/// A aba Jogar: os 4 modos, a chama dos dias seguidos e o que se jogou
/// hoje (Jogar). Sem nada hoje, o JogarVazio; depois de um treino, o
/// aviso do JogarOk. «Praticar» abre a folha «Treino rápido».
class EcraJogar extends ConsumerStatefulWidget {
  const EcraJogar({super.key});

  @override
  ConsumerState<EcraJogar> createState() => _EstadoJogar();
}

class _EstadoJogar extends ConsumerState<EcraJogar> {
  /// Quanto tempo o aviso do JogarOk fica à vista.
  static const duracaoAviso = Duration(seconds: 3);

  Timer? _fimAviso;

  @override
  void dispose() {
    _fimAviso?.cancel();
    super.dispose();
  }

  /// Praticar → «Começar treino» → o treino. Ao voltar, o aviso do JogarOk
  /// (se o treino chegou ao fim) fica uns segundos.
  Future<void> _praticar() async {
    final pedido = await abrirFolhaTreino(context);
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

  /// O Q01 (Dúvidas) ainda não tem desenho no fluxo novo.
  void _duvidas() => avisarFalha(context, 'As Dúvidas chegam em breve.');

  @override
  Widget build(BuildContext context) {
    final hoje = ref.watch(atividadeHojeProvider);
    final aviso = ref.watch(avisoJogarProvider);
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Margem.abas,
              4,
              Margem.abas,
              // O aviso não tapa a última linha.
              16 + 64,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: TituloAba('Jogar')),
                    ChamaDias(ref.watch(diasSeguidosProvider)),
                  ],
                ),
                const SizedBox(height: 12),
                _Modos(
                  onPraticar: _praticar,
                  onBatalha: () => context.push(Rotas.batalhas),
                  onSala: () => context.push(Rotas.criarSala),
                  onDuvidas: _duvidas,
                ),
                if (hoje.isEmpty) ...[
                  const SizedBox(height: 14),
                  _Vazio(onJogar: _praticar).entrar(context),
                ] else ...[
                  const SizedBox(height: 20),
                  Semantics(
                    header: true,
                    child: const Text('Hoje', style: Letra.seccao),
                  ),
                  for (final atividade in hoje) ...[
                    const SizedBox(height: 10),
                    LinhaAtividade.de(atividade).entrar(context),
                  ],
                ],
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

/// Os 4 modos, em grelha de 2 com 10 entre eles.
class _Modos extends StatelessWidget {
  const _Modos({
    required this.onPraticar,
    required this.onBatalha,
    required this.onSala,
    required this.onDuvidas,
  });

  final VoidCallback onPraticar;
  final VoidCallback onBatalha;
  final VoidCallback onSala;
  final VoidCallback onDuvidas;

  @override
  Widget build(BuildContext context) {
    Widget linha(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 10),
          Expanded(child: b),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        linha(
          CartaoModo(
            imagem: 'ic_diario.png',
            titulo: 'Praticar',
            detalhe: 'Sozinho',
            onTap: onPraticar,
          ).entrar(context, atraso: const Duration(milliseconds: 100)),
          CartaoModo(
            imagem: 'ic_batalha.png',
            titulo: 'Batalha',
            detalhe: '1 contra 1',
            onTap: onBatalha,
          ).entrar(context, atraso: const Duration(milliseconds: 150)),
        ),
        const SizedBox(height: 10),
        linha(
          CartaoModo(
            imagem: 'ic_sala.png',
            titulo: 'Criar sala',
            detalhe: 'Com a turma',
            onTap: onSala,
          ).entrar(context, atraso: const Duration(milliseconds: 200)),
          CartaoModo(
            imagem: 'ic_cultura.png',
            titulo: 'Dúvidas',
            detalhe: 'Pede ajuda',
            onTap: onDuvidas,
          ).entrar(context, atraso: const Duration(milliseconds: 250)),
        ),
      ],
    );
  }
}

/// JogarVazio: ainda nada hoje.
class _Vazio extends StatelessWidget {
  const _Vazio({required this.onJogar});

  final VoidCallback onJogar;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Imagem('masc_le.png', largura: 96, altura: 96)),
          const SizedBox(height: 6),
          Text(
            'Ainda não jogaste hoje',
            textAlign: TextAlign.center,
            style: Letra.botao.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 4),
          const Text(
            'A tua actividade aparece aqui.',
            textAlign: TextAlign.center,
            style: Letra.apoio,
          ),
          const SizedBox(height: 14),
          Botao('Jogar a primeira', relevo: true, onTap: onJogar),
        ],
      ),
    );
  }
}
