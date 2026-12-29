import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../mundo/widgets/cartao_volta.dart';
import 'controlador_cadernos.dart';
import 'data/repositorio_quiz.dart';
import 'domain/caderno.dart';
import 'widgets/pilha_cadernos.dart';

/// Disciplinas (`actualizacao-fluxo → 2-disciplinas`): «Os teus cadernos»,
/// o cartão «Volta ao mundo» com o Dondo sentado em cima, e os 12 cadernos
/// numa pilha.
class EcraDisciplinas extends ConsumerWidget {
  const EcraDisciplinas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cadernos = ref.watch(cadernosProvider);
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: switch (cadernos) {
          AsyncValue(:final value?) => _Conteudo(value),
          AsyncError() => Column(
            children: [
              _topo(context),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref.invalidate(disciplinasProvider),
                ),
              ),
            ],
          ),
          _ => const ACarregar(),
        },
      ),
    );
  }
}

Widget _topo(BuildContext context) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
  child: Topo(onVoltar: () => context.popOrGo(Rotas.inicio)),
);

class _Conteudo extends StatelessWidget {
  const _Conteudo(this.cadernos);

  final List<Caderno> cadernos;

  /// O Dondo: 158 de lado, 20 da direita, sentado 5 dentro do cartão da
  /// Volta ao mundo.
  static const _dondo = 158.0;
  static const _direitaDondo = 20.0;
  static const _sentado = 5.0;

  /// O cartão sai 4 da margem dos cadernos, de cada lado.
  static const _margemCartao = Margem.abas - 4;

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.05,
    letterSpacing: -1.2,
    color: Cor.texto,
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _topo(context),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: Margem.abas + 1),
            child: Semantics(
              header: true,
              label: 'Os teus cadernos',
              child: const ExcludeSemantics(
                child: Text('Os teus\ncadernos', style: _titulo),
              ),
            ),
          ).entrar(context),
          const SizedBox(height: 24),
          // O Dondo vai preso ao cartão: fica sentado nele mesmo quando o
          // título cresce com a letra grande.
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: _margemCartao),
                child: CartaoVolta(),
              ),
              Positioned(
                top: _sentado - _dondo,
                right: _direitaDondo,
                child: IgnorePointer(
                  child: const Imagem(
                    'dondo3d/dondo3d_pensa.png',
                    largura: _dondo,
                    altura: _dondo,
                    reduzir: true,
                  ).entrar(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
            child: PilhaCadernos(
              cadernos: cadernos,
              onAbrir: (caderno) => context.go(Rotas.percebe(caderno.id)),
            ),
          ),
        ],
      ),
    );
  }
}
