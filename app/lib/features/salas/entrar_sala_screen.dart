import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../jogar/widgets/avatar_jogador.dart';
import 'data/repositorio_salas.dart';
import 'domain/sala.dart';

/// Entrar numa sala (`3-entrar-numa-sala`): as 6 casas do código, com o
/// teclado de números. Ao 6.º algarismo entra sozinho; se não houver sala
/// ou estiver cheia, as casas ficam vermelhas e o aviso diz porquê.
/// «Colar» só aparece com 6 algarismos copiados; «A tua turma está a
/// jogar», só com uma sala da turma aberta.
class EcraEntrarSala extends ConsumerStatefulWidget {
  const EcraEntrarSala({super.key});

  @override
  ConsumerState<EcraEntrarSala> createState() => _EstadoEntrarSala();
}

class _EstadoEntrarSala extends ConsumerState<EcraEntrarSala> {
  final _codigo = TextEditingController();
  String? _erro;
  var _aEntrar = false;

  /// Os 6 algarismos copiados, para «Colar»; `null` se não há.
  String? _copiado;
  late final _ciclo = AppLifecycleListener(onResume: _verCopiado);

  /// Um código de sala, com ou sem espaços («482 915»).
  static final _soCodigo = RegExp('^[0-9]{${Sala.algarismos}}\$');

  static const semSala = 'Não há nenhuma sala com este código.';
  static const cheia = 'Esta sala já está cheia.';

  @override
  void initState() {
    super.initState();
    _ciclo;
    _verCopiado();
    // Escrever outra vez apaga o aviso.
    _codigo.addListener(() {
      if (_erro != null && _codigo.text.length < Sala.algarismos) {
        setState(() => _erro = null);
      }
    });
  }

  /// Lê o que está copiado: «482 915» ou «482915» servem.
  Future<void> _verCopiado() async {
    final texto = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    final algarismos = texto?.replaceAll(' ', '').trim();
    final codigo = algarismos != null && _soCodigo.hasMatch(algarismos)
        ? algarismos
        : null;
    if (mounted && codigo != _copiado) setState(() => _copiado = codigo);
  }

  void _colar(String codigo) {
    _codigo.text = codigo;
    unawaited(_entrar(codigo));
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _entrar(String codigo) async {
    if (_aEntrar) return;
    setState(() {
      _aEntrar = true;
      _erro = null;
    });
    String? erro;
    try {
      final sala = await ref.read(repositorioSalasProvider).entrar(codigo);
      // Voltar da sala leva a Jogar, não aqui.
      if (mounted) context.pushReplacement(Rotas.sala(sala.codigo));
      return;
    } on SalaNaoEncontrada {
      erro = semSala;
    } on SalaCheia {
      erro = cheia;
    } on Object {
      erro = AvisoErro.semInternet;
    }
    if (!mounted) return;
    setState(() {
      _aEntrar = false;
      _erro = erro;
    });
    // Para escrever outro código por cima.
    _codigo.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _codigo.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final erro = _erro;
    final copiado = _copiado;
    final turma = ref.watch(salaDaTurmaProvider).value;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Topo(
                titulo: 'Entrar numa sala',
                grande: true,
                onVoltar: () => context.voltarOuIr(Rotas.jogar),
              ),
              const SizedBox(height: 10),
              Text(
                'Escreve o código que o teu colega partilhou.',
                style: context.letra.corpo.copyWith(
                  fontSize: 17,
                  color: context.cores.textoSecundario,
                ),
              ),
              const SizedBox(height: 18),
              CampoCodigo(
                controller: _codigo,
                casas: Sala.algarismos,
                errado: erro != null,
                rotulo: 'Código da sala, ${Sala.algarismos} algarismos',
                onCompleto: _entrar,
              ),
              if (erro != null) AvisoErro(erro),
              if (copiado != null && !_aEntrar) ...[
                const SizedBox(height: 14),
                Center(
                  child: BotaoNaLinha(
                    'Colar ${copiado.substring(0, 3)} ${copiado.substring(3)}',
                    rotulo: 'Colar o código $copiado',
                    onTap: () => _colar(copiado),
                  ),
                ),
              ],
              if (_aEntrar) ...[
                const SizedBox(height: 24),
                const Center(child: ACarregar()),
              ],
              if (turma != null) ...[
                const SizedBox(height: 28),
                const TituloGrupo('A tua turma está a jogar'),
                _CartaoTurma(
                  turma,
                  onEntrar: _aEntrar ? null : () => _entrar(turma.codigo),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A sala aberta da turma: três caras, o nome, quantos já lá estão e
/// «Entrar».
class _CartaoTurma extends StatelessWidget {
  const _CartaoTurma(this.turma, {required this.onEntrar});

  final SalaTurma turma;
  final VoidCallback? onEntrar;

  static const _cara = 36.0;
  static const _passo = 22.0;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final caras = turma.jogadores.take(3).toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      decoration: BoxDecoration(
        color: cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        border: Border.all(color: cores.contornoBloco),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: _cara + _passo * (caras.length - 1).clamp(0, 2),
              height: _cara,
              child: Stack(
                children: [
                  for (final (i, jogador) in caras.indexed)
                    Positioned(
                      left: i * _passo,
                      child: AvatarJogador(jogador, tamanho: _cara),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(turma.turma, style: context.letra.tituloCartao),
                  Text(
                    turma.ocupacao,
                    style: context.letra.corpo.copyWith(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(width: 96, child: Botao('Entrar', onTap: onEntrar)),
        ],
      ),
    );
  }
}
