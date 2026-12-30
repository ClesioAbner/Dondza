import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../jogar/data/repositorio_amigos.dart';
import '../jogar/domain/jogador.dart';

/// «Pessoas bloqueadas» (Privacidade e termos): uma linha por pessoa, com
/// «Desbloquear». Vazia: «Não bloqueaste ninguém.»
class EcraBloqueadas extends ConsumerWidget {
  const EcraBloqueadas({super.key});

  static const vazio = 'Não bloqueaste ninguém.';

  Future<void> _desbloquear(
    BuildContext context,
    WidgetRef ref,
    Jogador pessoa,
  ) async {
    try {
      await ref.read(repositorioAmigosProvider).desbloquear(pessoa.id);
    } on Object {
      if (context.mounted) {
        avisarFalha(context, AvisoErro.semInternet);
      }
      return;
    }
    ref.invalidate(bloqueadasProvider);
    if (context.mounted) avisarFalha(context, 'Desbloqueaste ${pessoa.nome}.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = ref.watch(bloqueadasProvider);
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TopoTitulo(
              'Pessoas bloqueadas',
              onVoltar: () => context.voltarOuIr(Rotas.privacidade),
            ),
            Expanded(
              child: switch (pessoas) {
                AsyncData(value: []) => const _Vazio(),
                AsyncData(:final value) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.abas,
                    16,
                    Margem.abas,
                    24,
                  ),
                  children: [
                    ListaFina(
                      linhas: [
                        for (final pessoa in value)
                          LinhaFina(
                            pessoa.nome,
                            fim: _Desbloquear(
                              nome: pessoa.nome,
                              onTap: () => _desbloquear(context, ref, pessoa),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                AsyncError() => ErroCarregar(
                  onTentar: () => ref.invalidate(bloqueadasProvider),
                ),
                _ => const _Esqueleto(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// «Desbloquear», em texto verde, com 48 de altura para o dedo.
class _Desbloquear extends StatelessWidget {
  const _Desbloquear({required this.nome, required this.onTap});

  final String nome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Desbloquear $nome',
      child: SizedBox(
        height: Altura.toque,
        child: Center(
          widthFactor: 1,
          child: Text(
            'Desbloquear',
            style: context.letra.botao.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.cores.verdeEscuro,
            ),
          ),
        ),
      ),
    );
  }
}

class _Vazio extends StatelessWidget {
  const _Vazio();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Imagem('masc_boa.png', largura: 120, altura: 120),
          const SizedBox(height: 16),
          Text(
            EcraBloqueadas.vazio,
            textAlign: TextAlign.center,
            style: context.letra.corpo.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

/// A carregar: três linhas cinzentas.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A carregar',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Margem.abas, 30, Margem.abas, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < 3; i++)
              const Padding(
                padding: EdgeInsets.only(bottom: 30),
                child: Esqueleto(largura: 200, altura: 20, raio: 8),
              ),
          ],
        ),
      ),
    );
  }
}
