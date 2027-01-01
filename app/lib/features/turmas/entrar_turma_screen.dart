import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../jogar/widgets/avatar_jogador.dart';
import 'data/repositorio_turmas.dart';
import 'domain/turma.dart';

/// Entrar numa turma (`4-entrar-com-codigo`, `4-entrar-confirmar`): as 8
/// casas do código. Ao 8.º algarismo procura a turma e pergunta «É esta?»,
/// com o nome, quantas pessoas e quem a criou; só entra com «Entrar na
/// turma». Quem já lá está vai directo para a turma (a aba Turma da Liga).
/// O link do convite abre aqui, com o [codigo] já escrito.
class EcraEntrarTurma extends ConsumerStatefulWidget {
  const EcraEntrarTurma({super.key, this.codigo});

  /// O código do convite; o que não são algarismos sai.
  final String? codigo;

  static const semTurma = 'Não há nenhuma turma com este código.';
  static const cheia = 'Esta turma já está cheia.';
  static const muitasVezes = 'Tentaste muitas vezes. Espera um pouco.';

  @override
  ConsumerState<EcraEntrarTurma> createState() => _EstadoEntrarTurma();
}

class _EstadoEntrarTurma extends ConsumerState<EcraEntrarTurma> {
  final _codigo = TextEditingController();

  /// A turma encontrada, à espera de «Entrar na turma».
  Turma? _turma;
  String? _erro;
  var _aProcurar = false;
  var _aEntrar = false;

  /// O código copiado («4829 1570»), para «Colar»; `null` se não há.
  String? _copiado;
  late final _ciclo = AppLifecycleListener(onResume: _verCopiado);

  @override
  void initState() {
    super.initState();
    _ciclo;
    _codigo.addListener(_mudou);
    if (widget.codigo case final codigo?) {
      final limpo = Turma.limpar(codigo);
      _codigo.text = limpo.substring(
        0,
        limpo.length.clamp(0, Turma.algarismos),
      );
      // O convite traz o código inteiro: procura logo.
      if (_codigo.text.length == Turma.algarismos) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _procurar(_codigo.text),
        );
      }
    } else {
      unawaited(_verCopiado());
    }
  }

  @override
  void dispose() {
    _ciclo.dispose();
    _codigo.dispose();
    super.dispose();
  }

  /// Mudar o código apaga o aviso e a turma encontrada.
  void _mudou() {
    if (_codigo.text.length < Turma.algarismos &&
        (_erro != null || _turma != null)) {
      setState(() {
        _erro = null;
        _turma = null;
      });
    }
  }

  Future<void> _verCopiado() async {
    final texto = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    final codigo = Turma.eCodigo(texto) ? Turma.limpar(texto!) : null;
    if (mounted && codigo != _copiado) setState(() => _copiado = codigo);
  }

  /// O que se pode dizer de cada falha do servidor.
  static String _mensagem(Object erro) => switch (erro) {
    TurmaNaoEncontrada() => EcraEntrarTurma.semTurma,
    TurmaCheia() => EcraEntrarTurma.cheia,
    MuitasTentativas() => EcraEntrarTurma.muitasVezes,
    _ => AvisoErro.semInternet,
  };

  Future<void> _procurar(String codigo) async {
    if (_aProcurar) return;
    setState(() {
      _aProcurar = true;
      _erro = null;
      _turma = null;
    });
    Turma? turma;
    String? erro;
    try {
      turma = await ref.read(repositorioTurmasProvider).porCodigo(codigo);
    } on Object catch (e) {
      erro = _mensagem(e);
    }
    if (!mounted) return;
    if (turma != null && turma.souMembro) {
      context.pushReplacement(Rotas.ligaTurma);
      return;
    }
    setState(() {
      _aProcurar = false;
      _turma = turma;
      _erro = erro;
    });
    if (erro != null) {
      // Para escrever outro código por cima.
      _codigo.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _codigo.text.length,
      );
    }
  }

  Future<void> _entrar(Turma turma) async {
    setState(() => _aEntrar = true);
    try {
      await ref.read(repositorioTurmasProvider).entrar(turma.codigo);
      if (mounted) context.pushReplacement(Rotas.ligaTurma);
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _aEntrar = false;
        _turma = null;
        _erro = _mensagem(e);
      });
    }
  }

  void _colar(String codigo) => _codigo.text = codigo;

  @override
  Widget build(BuildContext context) {
    final erro = _erro;
    final turma = _turma;
    final copiado = _copiado;
    final escrito = _codigo.text.isNotEmpty;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Topo(
                titulo: 'Entrar numa turma',
                grande: true,
                onVoltar: () => context.voltarOuIr(Rotas.liga),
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
                casas: Turma.algarismos,
                grupo: 4,
                errado: erro != null,
                rotulo: 'Código da turma, ${Turma.algarismos} algarismos',
                onCompleto: _procurar,
              ),
              if (erro != null) AvisoErro(erro),
              if (copiado != null && !escrito) ...[
                const SizedBox(height: 14),
                Center(
                  child: BotaoNaLinha(
                    'Colar ${copiado.substring(0, 4)} ${copiado.substring(4)}',
                    rotulo: 'Colar o código $copiado',
                    onTap: () => _colar(copiado),
                  ),
                ),
              ],
              if (_aProcurar) ...[
                const SizedBox(height: 24),
                const Center(child: ACarregar()),
              ],
              if (turma != null) ...[
                const SizedBox(height: 24),
                _EEsta(turma, onEntrar: _aEntrar ? null : () => _entrar(turma)),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// «É esta?»: o cartão verde com o nome, «28 colegas, criada por Ayrton»,
/// três caras e «Entrar na turma».
class _EEsta extends StatelessWidget {
  const _EEsta(this.turma, {required this.onEntrar});

  final Turma turma;
  final VoidCallback? onEntrar;

  static const _cara = 42.0;
  static const _passo = 28.0;

  @override
  Widget build(BuildContext context) {
    final caras = turma.caras.take(3).toList();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 15, 15),
      decoration: BoxDecoration(
        color: context.cores.cartaoVerde,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'É esta?',
                          style: context.letra.corpo.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: CorExtra.textoSobreVerde,
                          ),
                        ),
                        Text(
                          turma.nome,
                          style: context.letra.titulo.copyWith(
                            fontSize: 30,
                            color: CorExtra.branco,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          turma.resumo,
                          style: context.letra.corpo.copyWith(
                            fontSize: 16,
                            color: CorExtra.textoSobreVerde,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (caras.isNotEmpty) ...[
                const SizedBox(width: 10),
                ExcludeSemantics(
                  child: SizedBox(
                    width: _cara + _passo * (caras.length - 1),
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
              ],
            ],
          ),
          const SizedBox(height: 18),
          Botao.branco('Entrar na turma', onTap: onEntrar),
        ],
      ),
    );
  }
}
