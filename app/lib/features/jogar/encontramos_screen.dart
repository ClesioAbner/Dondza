import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../design/design.dart';
import '../estudo/widgets/redirecionar.dart';
import '../perfil/widgets/foto_perfil.dart';
import 'controlador_duelo.dart';
import 'domain/duelo.dart';
import 'widgets/caderno_aberto.dart';

/// Encontrámos (`6-jogar/3-encontramos`) ou, se ninguém apareceu, «Jogas
/// comigo!» com o Dondo (`4-ninguem-apareceu`, sempre dito como treino).
///
/// As páginas abrem-se (350 ms), as fotografias caem no sítio (250 ms) e
/// só depois começa 3, 2, 1. As perguntas pedem-se logo ao abrir. Se o
/// adversário sair antes do início, volta-se a procurar.
class EcraEncontramos extends ConsumerStatefulWidget {
  const EcraEncontramos({super.key});

  /// Quanto dura cada número da contagem.
  static const passoContagem = Duration(seconds: 1);

  @override
  ConsumerState<EcraEncontramos> createState() => _EstadoEncontramos();
}

class _EstadoEncontramos extends ConsumerState<EcraEncontramos>
    with SingleTickerProviderStateMixin {
  static const _abrir = Duration(milliseconds: 350);
  static const _cair = Duration(milliseconds: 250);

  late final _entrada = AnimationController(
    vsync: this,
    duration: _abrir + _cair,
  );

  Future<bool>? _perguntas;
  Timer? _contagem;
  var _falta = 3;
  var _saiu = false;

  @override
  void initState() {
    super.initState();
    final encontro = ref.read(encontroProvider);
    if (encontro == null) return;
    _perguntas = ref.read(controladorDueloProvider.notifier).comecar(encontro);
    unawaited(_esperarPerguntas());
    _entrada.addStatusListener((estado) {
      if (estado == AnimationStatus.completed) _contar();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrada.isAnimating || _entrada.isCompleted || _perguntas == null) {
      return;
    }
    if (context.semMovimento) {
      _entrada.value = 1;
      _contar();
    } else {
      _entrada.forward();
    }
  }

  @override
  void dispose() {
    _contagem?.cancel();
    _entrada.dispose();
    super.dispose();
  }

  /// O adversário saiu (ou não há rede): não se espera pela contagem.
  Future<void> _esperarPerguntas() async {
    try {
      final pronto = await _perguntas!;
      if (pronto || !mounted || _saiu) return;
      _saiu = true;
      avisarFalha(context, 'A pessoa saiu. Vamos procurar outra.');
      context.go(Rotas.procurar());
    } on Object {
      if (!mounted || _saiu) return;
      _saiu = true;
      avisarFalha(context, 'Sem ligação. Tenta outra vez.');
      context.go(Rotas.jogar);
    }
  }

  void _contar() {
    if (_contagem != null) return;
    _contagem = Timer.periodic(EcraEncontramos.passoContagem, (timer) async {
      if (_falta > 1) {
        setState(() => _falta--);
        return;
      }
      timer.cancel();
      final pronto = await _perguntas!.catchError((_) => false);
      if (mounted && pronto && !_saiu) context.go(Rotas.duelo);
    });
  }

  @override
  Widget build(BuildContext context) {
    final encontro = ref.watch(encontroProvider);
    if (encontro == null) return const Redirecionar(Rotas.jogar);
    final perfil = ref.watch(contaProvider.select((c) => c.profile));
    final outro = encontro.adversario;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (saiu) return;
        _saiu = true;
        ref.read(controladorDueloProvider.notifier).sair();
        context.go(Rotas.jogar);
      },
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: CorExtra.verdeEncontro,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Semantics(
                      header: true,
                      child: Text(
                        encontro.treino ? 'Jogas comigo!' : 'Encontrámos!',
                        style: Letra.tituloAba.copyWith(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.6,
                          color: CorExtra.branco,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 2, 6, 22),
                    child: Text(
                      '${RegrasDuelo.perguntas} perguntas misturadas',
                      style: Letra.corpo.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: CorExtra.textoSobreVerde,
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _entrada,
                    builder: (context, _) {
                      final abrir = Curves.easeOut.transform(
                        (_entrada.value *
                                (_abrir + _cair).inMilliseconds /
                                _abrir.inMilliseconds)
                            .clamp(0, 1),
                      );
                      final cair = Curves.easeOutBack.transform(
                        ((_entrada.value * (_abrir + _cair).inMilliseconds -
                                    _abrir.inMilliseconds) /
                                _cair.inMilliseconds)
                            .clamp(0, 1),
                      );
                      return CadernoAberto(
                        abrir: abrir,
                        cima: Semantics(
                          label: descricaoJogador(outro),
                          child: ExcludeSemantics(
                            child: PaginaJogador(
                              nome: outro.nome,
                              nivel: outro.bot
                                  ? 'Só para treinar'
                                  : outro.nivel,
                              vitorias: outro.bot ? null : outro.vitorias,
                              cor: Cor.verde,
                              cair: cair,
                              fotografia: outro.bot
                                  ? const ColoredBox(
                                      color: CorExtra.verdeClaro,
                                      child: Imagem(
                                        'dondo3d/dondo3d_boa.png',
                                        reduzir: true,
                                        largura: 112,
                                      ),
                                    )
                                  : Avatar(
                                      id: outro.id,
                                      foto: outro.foto,
                                      tamanho: 112,
                                      redondo: false,
                                    ),
                            ),
                          ),
                        ),
                        baixo: Semantics(
                          label:
                              'Tu, ${encontro.nivel}, '
                              '${encontro.vitorias} vitórias',
                          child: ExcludeSemantics(
                            child: PaginaJogador(
                              nome: perfil?.firstName ?? 'Tu',
                              nivel: encontro.nivel,
                              vitorias: encontro.vitorias,
                              cor: Cor.laranja,
                              inclinacao: 0.05,
                              cair: cair,
                              fotografia: perfil == null
                                  ? const SizedBox.shrink()
                                  : FotoPerfil(
                                      perfil: perfil,
                                      tamanho: 112,
                                      redondo: false,
                                    ),
                            ),
                          ),
                        ),
                        centro: _Contagem(_falta),
                      );
                    },
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Lápis na mão!',
                    textAlign: TextAlign.center,
                    style: Letra.tituloCartao.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: CorExtra.branco,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O círculo branco com o número da contagem, num anel laranja.
class _Contagem extends StatelessWidget {
  const _Contagem(this.falta);

  final int falta;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Começa em $falta',
      child: ExcludeSemantics(
        child: Container(
          width: 112,
          height: 112,
          padding: const EdgeInsets.all(7),
          decoration: const BoxDecoration(
            color: CorExtra.branco,
            shape: BoxShape.circle,
            boxShadow: Sombra.flutuante,
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Cor.laranja, width: 6),
            ),
            child: Text(
              '$falta',
              style: Letra.tituloAba.copyWith(
                fontSize: 60,
                fontWeight: FontWeight.w900,
                color: Cor.laranja,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
