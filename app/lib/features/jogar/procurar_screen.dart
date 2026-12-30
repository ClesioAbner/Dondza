import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_duelo.dart';
import 'data/repositorio_duelos.dart';
import 'domain/duelo.dart';

/// À procura (`6-jogar/2-a-procura`): o Dondo a pensar no meio de círculos,
/// com os avatares de quem também procura à volta, e uma barra de 10
/// segundos. Primeiro procura-se alguém do mesmo nível; a meio, qualquer
/// um. Se ninguém aparecer, joga-se contra o Dondo (treino).
///
/// «Cancelar» (ou voltar) sai da fila e volta a Jogar.
class EcraProcurar extends ConsumerStatefulWidget {
  const EcraProcurar({super.key, this.contra});

  /// Na desforra, o id do adversário.
  final String? contra;

  @override
  ConsumerState<EcraProcurar> createState() => _EstadoProcurar();
}

class _EstadoProcurar extends ConsumerState<EcraProcurar>
    with SingleTickerProviderStateMixin {
  late final _tempo = AnimationController(
    vsync: this,
    duration: RegrasDuelo.procura,
    // Mede tempo a sério: com as animações reduzidas não pode encurtar.
    animationBehavior: AnimationBehavior.preserve,
  );

  var _falhou = false;

  /// A procura em curso; ao cancelar, a que chegar já não conta.
  Object? _procura;

  @override
  void initState() {
    super.initState();
    _procurar();
  }

  @override
  void dispose() {
    _tempo.dispose();
    super.dispose();
  }

  Future<void> _procurar() async {
    final procura = _procura = Object();
    setState(() => _falhou = false);
    _tempo.forward(from: 0);
    try {
      final encontro = await ref
          .read(repositorioDuelosProvider)
          .procurar(contra: widget.contra);
      if (!mounted || procura != _procura) return;
      ref.read(encontroProvider.notifier).guardar(encontro);
      context.go(Rotas.encontramos);
    } on Object {
      if (mounted && procura == _procura) {
        _tempo.stop();
        setState(() => _falhou = true);
      }
    }
  }

  void _cancelar() {
    _procura = null;
    // Sai da fila sem esperar: se falhar, o servidor tira-nos por tempo.
    ref.read(repositorioDuelosProvider).sair().ignore();
    context.voltarOuIr(Rotas.jogar);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _cancelar();
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 0, Margem.ecra, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _falhou
                      ? ErroCarregar(onTentar: _procurar)
                      : _Procura(tempo: _tempo),
                ),
                Botao.suave('Cancelar', onTap: _cancelar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// O radar, o título e a barra dos 10 segundos. Faz scroll quando não
/// cabe (ecrã pequeno, letra grande).
class _Procura extends StatelessWidget {
  const _Procura({required this.tempo});

  final AnimationController tempo;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: limites.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              const _Radar(),
              const SizedBox(height: 28),
              AnimatedBuilder(
                animation: tempo,
                builder: (context, _) {
                  // A meio do tempo, aceita-se alguém de outro nível.
                  final qualquer = tempo.value >= 0.5;
                  return Semantics(
                    liveRegion: true,
                    header: true,
                    // Mais estreito, para partir como no PNG: «À procura
                    // de / alguém do teu nível».
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        qualquer
                            ? 'À procura de alguém para jogar'
                            : 'À procura de alguém do teu nível',
                        textAlign: TextAlign.center,
                        style: context.letra.tituloAba.copyWith(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.2,
                          height: 1.1,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              Text(
                'Se ninguém aparecer em ${RegrasDuelo.procura.inSeconds} '
                'segundos, jogas contra o Dondo.',
                textAlign: TextAlign.center,
                style: context.letra.corpo.copyWith(
                  fontSize: 18,
                  color: context.cores.textoSecundario,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 200,
                child: AnimatedBuilder(
                  animation: tempo,
                  builder: (context, _) => BarraProgresso(
                    valor: tempo.value,
                    rotulo: 'Tempo da procura',
                    altura: 8,
                    cor: Cor.laranja,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// Três círculos, o Dondo a pensar no meio e quatro avatares à volta, a
/// flutuar devagar (parados com movimento reduzido).
class _Radar extends StatefulWidget {
  const _Radar();

  @override
  State<_Radar> createState() => _EstadoRadar();
}

class _EstadoRadar extends State<_Radar> with SingleTickerProviderStateMixin {
  late final _flutuar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  static const _lado = 340.0;

  /// Os avatares à volta: qual, onde fica (a partir do centro) e o
  /// tamanho.
  static const _avatares = [
    (
      EscolhaAvatar(avatar: 'trancas', pele: 0, fundo: 1),
      Offset(-118, -112),
      54.0,
    ),
    (EscolhaAvatar(avatar: 'bone', pele: 2, fundo: 2), Offset(124, -106), 48.0),
    (EscolhaAvatar(avatar: 'afro', pele: 3, fundo: 4), Offset(-140, 86), 46.0),
    (EscolhaAvatar(avatar: 'lenco', pele: 1, fundo: 5), Offset(138, 82), 50.0),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.semMovimento) {
      _flutuar.stop();
    } else if (!_flutuar.isAnimating) {
      _flutuar.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _flutuar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _lado,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            for (final (diametro, cor) in [
              (_lado, context.cores.radar[0]),
              (250.0, context.cores.radar[1]),
              (166.0, context.cores.radar[2]),
            ])
              Container(
                width: diametro,
                height: diametro,
                decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
              ),
            const DondoReaccao(EstadoDondo.espera, tamanho: 220),
            for (final (i, (escolha, sitio, tamanho)) in _avatares.indexed)
              AnimatedBuilder(
                animation: _flutuar,
                builder: (context, child) {
                  // Cada um sobe e desce desfasado dos outros.
                  final fase = i.isEven ? _flutuar.value : 1 - _flutuar.value;
                  return Transform.translate(
                    offset: sitio + Offset(0, 4 - 8 * fase),
                    child: child,
                  );
                },
                child: Container(
                  width: tamanho + 8,
                  height: tamanho + 8,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: context.cores.cartao,
                    shape: BoxShape.circle,
                    boxShadow: Sombra.suave,
                  ),
                  child: ClipOval(
                    child: DesenhoDoAvatar(escolha, tamanho: tamanho),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
