import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_quiz.dart';
import 'domain/disciplina.dart';
import 'domain/fonte_ronda.dart';
import 'widgets/cartao_modo_geo.dart';

/// D_geo: os 4 jogos de imagens, as perguntas de Geografia e o Duelo de
/// bandeiras.
class EcraGeografia extends ConsumerWidget {
  const EcraGeografia({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = ref.watch(geografiaProvider);
    void jogar(ModoGeo modo) => context.push(Rotas.jogoGeo(modo.caminho));

    final ecra = EcraPasso(
      onVoltar: () => context.voltarOuIr(Rotas.disciplinas),
      titulo: 'Geografia',
      margem: Margem.abas,
      filhos: switch (resumo) {
        AsyncError() => [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(geografiaProvider),
            ),
          ),
        ],
        // A carregar, o ecrã é o mesmo: só os números ficam em cinzento.
        _ => [
          Text(
            'Aprende o mundo a olhar para ele.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: Letra.familia,
              fontSize: 14,
              height: Letra.alturaNormal,
              letterSpacing: 0,
              color: context.cores.textoSecundario,
            ),
          ),
          const SizedBox(height: 12),
          _Grelha(
            cartoes: [
              CartaoModoGeo(
                titulo: 'Que bandeira é?',
                detalhe: switch (resumo.value) {
                  final valor? => '${valor.paises} países',
                  null => null,
                },
                arte: const ArteBandeirasEmpilhadas(),
                onTap: () => jogar(ModoGeo.bandeira),
              ),
              CartaoModoGeo(
                titulo: 'Toca na certa',
                detalhe: 'Escolhe a imagem',
                arte: const ArteGrelhaBandeiras(),
                onTap: () => jogar(ModoGeo.escolhe),
              ),
              CartaoModoGeo(
                titulo: 'Que país é?',
                detalhe: 'Pela forma no mapa',
                arte: const Imagem('map_0.svg', largura: 96, altura: 96),
                onTap: () => jogar(ModoGeo.mapa),
              ),
              CartaoModoGeo(
                titulo: 'Culturas do mundo',
                detalhe: 'Monumentos e símbolos',
                arte: const Imagem('mk_torre.svg', largura: 96, altura: 96),
                onTap: () => jogar(ModoGeo.cultura),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CartaoLinha(
            titulo: 'Capitais, rios e montanhas',
            detalhe: switch (resumo.value) {
              final valor? => '${valor.perguntas} perguntas',
              null => null,
            },
            aCarregar: resumo.value == null,
            alturaMinima: 64,
            seta: true,
            inicio: const Imagem('ic_cultura.png', largura: 40, altura: 40),
            onTap: () =>
                context.push(Rotas.jogoDisciplina(Disciplina.geografia)),
          ).entrar(context, atraso: const Duration(milliseconds: 250)),
          const SizedBox(height: 16),
          const Spacer(),
          CartaoDuelo(onTap: () => context.push(Rotas.bandeiras)),
        ],
      },
    );
    return resumo is AsyncLoading ? ZonaEsqueleto(child: ecra) : ecra;
  }
}

/// A grelha de 2 colunas com 12 de intervalo.
class _Grelha extends StatelessWidget {
  const _Grelha({required this.cartoes});

  final List<Widget> cartoes;

  static const _intervalo = 12.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var linha = 0; linha * 2 < cartoes.length; linha++) ...[
          if (linha > 0) const SizedBox(height: _intervalo),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var coluna = 0; coluna < 2; coluna++) ...[
                  if (coluna > 0) const SizedBox(width: _intervalo),
                  Expanded(
                    child: cartoes[linha * 2 + coluna].entrar(
                      context,
                      atraso: Duration(
                        milliseconds: 50 * (linha * 2 + coluna + 1),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
