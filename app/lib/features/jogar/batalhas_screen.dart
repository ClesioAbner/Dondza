import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_duelos.dart';
import 'domain/duelo.dart';
import 'widgets/linha_atividade.dart';

/// Batalhas: a batalha 1 contra 1 (escolher a disciplina e «Procurar
/// adversário»), as últimas batalhas (cada uma abre a desforra) e o Duelo
/// de bandeiras.
class EcraBatalhas extends ConsumerStatefulWidget {
  const EcraBatalhas({super.key});

  @override
  ConsumerState<EcraBatalhas> createState() => _EstadoBatalhas();
}

class _EstadoBatalhas extends ConsumerState<EcraBatalhas> {
  var _disciplina = RegrasDuelo.disciplinas.first.valor;

  void _procurar({String? disciplina, String? contra}) =>
      context.push(Rotas.procurar(disciplina ?? _disciplina, contra: contra));

  @override
  Widget build(BuildContext context) {
    return EcraPasso(
      titulo: 'Batalhas',
      onVoltar: () => context.popOrGo(Rotas.jogar),
      filhos: [
        const _Destaque().entrar(context),
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Disciplina',
          opcoes: RegrasDuelo.disciplinas,
          escolhida: _disciplina,
          onEscolher: (d) => setState(() => _disciplina = d),
        ),
        _Ultimas(
          onDesforra: (batalha) => _procurar(
            disciplina: batalha.disciplina,
            contra: batalha.adversario.id,
          ),
        ),
        const SizedBox(height: 12),
        CartaoDuelo(onTap: () => context.push(Rotas.bandeiras)).entrar(context),
        const Spacer(),
      ],
      rodape: Botao('Procurar adversário', relevo: true, onTap: _procurar),
    );
  }
}

/// O cartão verde «1 contra 1 · 7 perguntas, 15 segundos cada».
class _Destaque extends StatelessWidget {
  const _Destaque();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Cor.verde,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: Sombra.suave,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    '1 contra 1',
                    style: Letra.destaque.copyWith(
                      fontSize: 20,
                      color: CorExtra.branco,
                    ),
                  ),
                ),
                Text(
                  '${RegrasDuelo.perguntas} perguntas, '
                  '${RegrasDuelo.segundos} segundos cada',
                  style: Letra.apoio.copyWith(
                    height: 16 * Letra.alturaNormal / 13,
                    color: CorExtra.verdeClaro,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Imagem('ic_batalha.png', largura: 96, altura: 96),
        ],
      ),
    );
  }
}

/// «Últimas batalhas»: a carregar, com erro, vazias ou a lista.
class _Ultimas extends ConsumerWidget {
  const _Ultimas({required this.onDesforra});

  final ValueChanged<BatalhaPassada> onDesforra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ultimas = ref.watch(ultimasBatalhasProvider);
    final List<Widget> linhas = switch (ultimas) {
      AsyncData(:final value) when value.isEmpty => [
        const SizedBox(height: 10),
        const Text(
          'Ainda não jogaste batalhas. A primeira conta já.',
          style: Letra.apoio,
        ),
      ],
      AsyncData(:final value) => [
        for (final batalha in value) ...[
          const SizedBox(height: 10),
          LinhaAtividade(
            icone: LinhaAtividade.iconeDoResultado(batalha.resultado),
            titulo: batalha.titulo,
            detalhe: batalha.detalhe,
            onTap: () => onDesforra(batalha),
          ).entrar(context),
        ],
      ],
      AsyncError() => [
        const SizedBox(height: 10),
        CartaoLinha(
          titulo: 'Não foi possível ver as batalhas',
          detalhe: 'Toca para tentar outra vez.',
          espacoDetalhe: 2,
          alturaMinima: 64,
          onTap: () => ref.invalidate(ultimasBatalhasProvider),
        ),
      ],
      _ => const [
        SizedBox(height: 10),
        Esqueleto(altura: 64, raio: Raio.cartao),
        SizedBox(height: 10),
        Esqueleto(altura: 64, raio: Raio.cartao),
      ],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        Semantics(
          header: true,
          child: Text(
            'Últimas batalhas',
            style: Letra.contador.copyWith(color: Cor.textoSecundario),
          ),
        ),
        ...linhas,
      ],
    );
  }
}
