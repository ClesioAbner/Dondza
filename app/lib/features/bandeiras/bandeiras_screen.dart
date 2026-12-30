import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../jogar/domain/jogador.dart';
import '../jogar/widgets/avatar_jogador.dart';
import 'controlador_bandeiras.dart';
import 'data/banco_bandeiras.dart';
import 'data/repositorio_progresso_bandeiras.dart';

/// As Bandeiras (`12-bandeiras/1-com-quem-jogas`): um toque numa linha e
/// começa, sem botão «Começar». Sozinho e contra o Dondo jogam no
/// telemóvel; com amigos abre uma sala já em «10 bandeiras». Em baixo,
/// quantas bandeiras já conhece.
class EcraBandeiras extends ConsumerWidget {
  const EcraBandeiras({super.key});

  /// Os vizinhos à volta de Moçambique, na fila de cima.
  static const _fila = ['za', 'mw', 'mz', 'tz', 'zm'];

  /// Duas caras de colegas, na linha «Com amigos».
  static const _amigos = [
    Jogador(id: 'nl', nome: 'Nelson', iniciais: 'NL'),
    Jogador(id: 'me', nome: 'Mércia', iniciais: 'ME'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conhecidas = ref.watch(progressoBandeirasProvider).conhecidas.total;
    final total = ref.watch(paisesBandeirasProvider).value?.length;
    void jogar(ModoBandeiras modo) =>
        context.push(Rotas.jogoBandeiras(modo.caminho));
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
                child: Topo(
                  titulo: 'Bandeiras',
                  grande: true,
                  onVoltar: () => context.voltarOuIr(Rotas.jogar),
                ),
              ),
              const SizedBox(height: 10),
              const _Fila(_fila),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Com quem queres jogar?',
                        style: context.letra.tituloAba.copyWith(
                          fontSize: 30,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    ListaDondza(
                      alturaLinha: 96,
                      tamanhoIcone: 52,
                      grande: true,
                      linhas: [
                        LinhaLista(
                          titulo: 'Sozinho',
                          subtitulo: 'Com calma, sem relógio',
                          icone: const IconeModo('modo_sozinho.svg', lado: 52),
                          onTap: () => jogar(ModoBandeiras.sozinho),
                        ),
                        LinhaLista(
                          titulo: 'Contra o Dondo',
                          subtitulo: 'Ele joga ao teu nível',
                          icone: const AvatarJogador(
                            Jogador.dondo,
                            tamanho: 52,
                          ),
                          onTap: () => jogar(ModoBandeiras.dondo),
                        ),
                        LinhaLista(
                          titulo: 'Com amigos',
                          subtitulo: 'De 2 a 10 pessoas',
                          icone: const _DuasCaras(_amigos),
                          onTap: () => context.push(Rotas.criarSalaBandeiras),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    if (total != null)
                      _Conhecidas(conhecidas: conhecidas, total: total),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fila de bandeiras do topo, com Moçambique ao meio e as das pontas
/// cortadas pelo ecrã. Só enfeita.
class _Fila extends StatelessWidget {
  const _Fila(this.codigos);

  final List<String> codigos;

  static const _largura = 102.0;
  static const _altura = 77.0;
  static const _intervalo = 10.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: _altura,
        child: ClipRect(
          child: OverflowBox(
            maxWidth: double.infinity,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _intervalo,
              children: [
                for (final codigo in codigos)
                  Bandeira(
                    codigo,
                    largura: _largura,
                    altura: _altura,
                    raio: 10,
                    anel: Bandeira.contornoFino,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Duas caras, uma por cima da outra.
class _DuasCaras extends StatelessWidget {
  const _DuasCaras(this.pessoas);

  final List<Jogador> pessoas;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -4,
            top: 8,
            child: AvatarJogador(pessoas[0], tamanho: 36),
          ),
          Positioned(
            left: 20,
            top: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.cores.cartao,
              ),
              child: Padding(
                padding: const EdgeInsets.all(1.5),
                child: AvatarJogador(pessoas[1], tamanho: 33),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «Bandeiras que já conheces 12 de 46», com a barra.
class _Conhecidas extends StatelessWidget {
  const _Conhecidas({required this.conhecidas, required this.total});

  final int conhecidas;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Bandeiras que já conheces: $conhecidas de $total',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bandeiras que já conheces',
                  style: context.letra.corpo.copyWith(
                    fontSize: 17,
                    color: context.cores.textoSecundario,
                  ),
                ),
              ),
              Text(
                '$conhecidas de $total',
                style: context.letra.botao.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: context.cores.texto,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 8,
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : conhecidas / total,
                color: context.cores.verde,
                backgroundColor: context.cores.esqueleto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
