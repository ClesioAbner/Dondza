import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../estudo/widgets/redirecionar.dart';
import 'controlador_duelo.dart';
import 'domain/duelo.dart';
import 'widgets/avatar_jogador.dart';

/// Encontrámos (`6-jogar/3-encontramos`) ou, se ninguém apareceu, «Jogas
/// com o Dondo» (`4-ninguem-apareceu`, sempre dito como treino): o mesmo
/// ecrã, em fundo liso verde-escuro, com os dois avatares de 124, o nome,
/// as batalhas ganhas e a contagem 3, 2, 1.
///
/// Os avatares entram dos lados (250 ms) e só depois começa a contagem.
/// As perguntas pedem-se logo ao abrir. Se o adversário sair antes do
/// início, volta-se a procurar, sem penalizar ninguém.
class EcraEncontramos extends ConsumerStatefulWidget {
  const EcraEncontramos({super.key});

  /// Quanto dura cada número da contagem.
  static const passoContagem = Duration(seconds: 1);

  @override
  ConsumerState<EcraEncontramos> createState() => _EstadoEncontramos();
}

class _EstadoEncontramos extends ConsumerState<EcraEncontramos>
    with SingleTickerProviderStateMixin {
  static const _entrar = Duration(milliseconds: 250);
  static const _avatar = 124.0;

  late final _entrada = AnimationController(vsync: this, duration: _entrar);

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

  void _sair() {
    _saiu = true;
    ref.read(controladorDueloProvider.notifier).sair();
    context.go(Rotas.jogar);
  }

  @override
  Widget build(BuildContext context) {
    final encontro = ref.watch(encontroProvider);
    if (encontro == null) return const Redirecionar(Rotas.jogar);
    final outro = encontro.adversario;
    final branco = context.letra.corpo.copyWith(
      color: CorExtra.textoSobreVerde,
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _sair();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Cor.verdeEscuro,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, limites) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: limites.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Margem.ecra,
                        52,
                        Margem.ecra,
                        36,
                      ),
                      child: Column(
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              encontro.treino
                                  ? 'Jogas com o Dondo'
                                  : 'Encontrámos!',
                              textAlign: TextAlign.center,
                              style: context.letra.pergunta.copyWith(
                                fontSize: 36,
                                letterSpacing: -1.2,
                                color: CorExtra.branco,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            encontro.treino
                                ? 'Só para treinar'
                                : '${RegrasDuelo.perguntas} perguntas misturadas',
                            style: branco.copyWith(fontSize: 17),
                          ),
                          const SizedBox(height: 58),
                          AnimatedBuilder(
                            animation: _entrada,
                            builder: (context, _) {
                              final t = Curves.easeOutCubic.transform(
                                _entrada.value,
                              );
                              return Row(
                                children: [
                                  Expanded(
                                    child: FractionalTranslation(
                                      translation: Offset(-(1 - t) * 1.2, 0),
                                      child: _Lado(
                                        jogador: Jogador.tu,
                                        nome: 'Tu',
                                        abaixo: _ganhas(encontro.vitorias),
                                        tamanho: _avatar,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: FractionalTranslation(
                                      translation: Offset((1 - t) * 1.2, 0),
                                      child: _Lado(
                                        jogador: outro,
                                        nome: outro.nome,
                                        abaixo: outro.bot
                                            ? 'Treino'
                                            : _ganhas(outro.vitorias ?? 0),
                                        tamanho: _avatar,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          const Spacer(),
                          const SizedBox(height: 32),
                          AnelTempo(
                            valor: _falta,
                            // Como no PNG: o anel já começou a esvaziar.
                            fraccao: (_falta - 0.25) / 3,
                            rotulo: 'Começa em $_falta',
                            tamanho: 140,
                            espessura: 9,
                            trilho: CorExtra.brancoTrilho,
                            corNumero: CorExtra.branco,
                            letra: 64,
                          ),
                          const Spacer(),
                          const SizedBox(height: 32),
                          Text(
                            'Lápis na mão!',
                            style: context.letra.botao.copyWith(
                              fontSize: 18,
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
            ),
          ),
        ),
      ),
    );
  }

  /// «12 ganhas», «1 ganha».
  static String _ganhas(int n) => n == 1 ? '1 ganha' : '$n ganhas';
}

/// Um lado: o avatar de 124, o nome e, por baixo, as ganhas (ou «Treino»).
class _Lado extends StatelessWidget {
  const _Lado({
    required this.jogador,
    required this.nome,
    required this.abaixo,
    required this.tamanho,
  });

  final Jogador jogador;
  final String nome;
  final String abaixo;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$nome, $abaixo',
      excludeSemantics: true,
      child: Column(
        children: [
          AvatarJogador(jogador, tamanho: tamanho),
          const SizedBox(height: 14),
          Text(
            nome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.letra.destaque.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: CorExtra.branco,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            abaixo,
            style: context.letra.corpo.copyWith(
              fontSize: 15,
              color: CorExtra.textoSobreVerde,
            ),
          ),
        ],
      ),
    );
  }
}
