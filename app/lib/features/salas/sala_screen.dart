import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/perfil.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import '../jogar/domain/jogador.dart';
import 'controlador_jogo_grupo.dart';
import 'data/repositorio_salas.dart';
import 'domain/jogo_grupo.dart';
import 'domain/sala.dart';
import 'widgets/carteiras_sala.dart';
import 'widgets/escolha_lugares.dart';
import 'widgets/folha_jogador.dart';
import 'widgets/folha_jogo.dart';
import 'widgets/quadro_codigo.dart';

/// Sala: a sala de espera da turma, ao vivo. O código a giz no quadro
/// (tocar copia-o), «Quantos jogam?» e as carteiras de quem já entrou.
/// Quem manda na sala muda o jogo e os lugares, chama mais colegas e
/// começa; os outros esperam por essa pessoa. Quando o jogo começa, abre-se
/// o jogo. Cada um joga por si.
class EcraSala extends ConsumerStatefulWidget {
  const EcraSala({super.key, required this.codigo});

  final String codigo;

  @override
  ConsumerState<EcraSala> createState() => _EstadoSala();
}

class _EstadoSala extends ConsumerState<EcraSala> {
  /// O jogo a começar: só se pede uma vez.
  var _aComecar = false;

  RepositorioSalas get _repositorio => ref.read(repositorioSalasProvider);

  static const _semLigacao = 'Sem ligação. Tenta outra vez.';

  void _sair() {
    unawaited(_repositorio.sair(widget.codigo).catchError((Object _) {}));
    context.voltarOuIr(Rotas.jogar);
  }

  /// Corre [accao] no servidor; se falhar, avisa.
  Future<void> _pedir(Future<void> Function() accao) async {
    try {
      await accao();
    } on Object {
      if (mounted) avisarFalha(context, _semLigacao);
    }
  }

  Future<void> _copiar(Sala sala) async {
    await Clipboard.setData(ClipboardData(text: sala.codigo));
    if (mounted) avisarFalha(context, 'Código copiado.');
  }

  /// «Chamar mais»: a folha de partilha do Android, com o código.
  Future<void> _chamar(Sala sala) async {
    try {
      await ref.read(partilhaProvider).partilhar(sala.convite);
    } on Object {
      if (mounted) avisarFalha(context, 'Não foi possível partilhar.');
    }
  }

  Future<void> _mudarJogo(Sala sala) async {
    final config = await abrirFolhaJogo(context, atual: sala.config);
    if (config == null || config == sala.config || !mounted) return;
    await _pedir(() => _repositorio.mudarJogo(widget.codigo, config));
  }

  /// A sala diz que começou: as perguntas e o jogo.
  Future<void> _jogar(Sala sala) async {
    if (_aComecar) return;
    _aComecar = true;
    try {
      await ref
          .read(controladorJogoGrupoProvider.notifier)
          .comecar(JogoDaSala(codigo: sala.codigo, config: sala.config));
      if (mounted) context.go(Rotas.jogoGrupo);
    } on Object {
      if (mounted) avisarFalha(context, _semLigacao);
    } finally {
      _aComecar = false;
    }
  }

  Future<void> _colega(String id, Sala sala) async {
    final jogador = sala.jogadores.firstWhere((j) => j.id == id);
    final accao = await abrirFolhaJogador(context, jogador);
    if (accao == null || !mounted) return;
    try {
      switch (accao) {
        case AccaoJogador.reportar:
          await _repositorio.reportar(widget.codigo, jogador.id);
          if (mounted) avisarFalha(context, 'Obrigado. Vamos rever.');
        case AccaoJogador.bloquear:
          await _repositorio.bloquear(widget.codigo, jogador.id);
          if (mounted) avisarFalha(context, 'Bloqueaste ${jogador.nome}.');
      }
    } on Object {
      if (mounted) avisarFalha(context, _semLigacao);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = salaProvider(widget.codigo);
    ref.listen(provider, (_, proxima) {
      if (proxima.value case final sala? when sala.comecou) {
        unawaited(_jogar(sala));
      }
    });
    return switch (ref.watch(provider)) {
      AsyncData(:final value) => _salaDeEspera(value),
      AsyncError(:final error) => EcraPasso(
        titulo: 'Sala da turma',
        onVoltar: _sair,
        filhos: [
          Expanded(
            child: error is SalaNaoEncontrada
                ? const _SalaFechada()
                : ErroCarregar(onTentar: () => ref.invalidate(provider)),
          ),
        ],
      ),
      _ => EcraPasso(
        titulo: 'Sala da turma',
        onVoltar: _sair,
        filhos: const [Expanded(child: ACarregar())],
      ),
    };
  }

  Widget _salaDeEspera(Sala sala) {
    final perfil = ref.watch(contaProvider).perfil;
    final largura = MediaQuery.sizeOf(context).width - 2 * Margem.ecra;
    return EcraPasso(
      onVoltar: _sair,
      rotuloTopo: 'Sair da sala',
      direitaTopo: sala.souAnfitriao
          ? _MudarJogo(onTap: () => _mudarJogo(sala))
          : null,
      filhos: [
        Semantics(
          header: true,
          child: Text(
            'Sala de ${_nome(sala.anfitriao, perfil)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Letra.pergunta.copyWith(
              fontSize: 34,
              height: 1.15,
              letterSpacing: -1.2,
            ),
          ),
        ).entrar(context),
        const SizedBox(height: 12),
        QuadroCodigo(
          sala: sala,
          onCopiar: () => _copiar(sala),
        ).entrar(context, atraso: const Duration(milliseconds: 80)),
        const SizedBox(height: 16),
        EscolhaLugares(
          sala: sala,
          onEscolher: sala.souAnfitriao
              ? (n) => _pedir(() => _repositorio.mudarLugares(widget.codigo, n))
              : null,
        ),
        const Spacer(),
        const SizedBox(height: 20),
        CarteirasSala(
          lugares: sala.lugares,
          largura: largura,
          ocupantes: [for (final j in sala.jogadores) _ocupante(j, perfil)],
          onTocar: (ocupante) => _colega(ocupante.id, sala),
        ),
        const SizedBox(height: 12),
        const Spacer(),
      ],
      rodape: _Botoes(
        sala: sala,
        anfitriao: _nome(sala.anfitriao, perfil),
        onChamar: () => _chamar(sala),
        onComecar: () => _pedir(() => _repositorio.comecar(widget.codigo)),
      ),
    );
  }

  /// Tu apareces com o teu primeiro nome e a tua fotografia.
  static String _nome(Jogador jogador, Perfil? perfil) =>
      jogador.souEu && perfil != null ? perfil.primeiroNome : jogador.nome;

  static Ocupante _ocupante(Jogador jogador, Perfil? perfil) => Ocupante(
    id: jogador.souEu && perfil != null ? perfil.identificador : jogador.id,
    nome: _nome(jogador, perfil),
    foto: jogador.souEu ? perfil?.foto : jogador.foto,
    ficheiro: jogador.souEu ? perfil?.fotografia : null,
    souEu: jogador.souEu,
  );
}

/// «Mudar o jogo», em verde, no canto do topo.
class _MudarJogo extends StatelessWidget {
  const _MudarJogo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      child: SizedBox(
        height: Altura.toque,
        child: Center(
          widthFactor: 1,
          child: Text(
            'Mudar o jogo',
            style: Letra.seccao.copyWith(color: Cor.verdeEscuro),
          ),
        ),
      ),
    );
  }
}

/// Em baixo: «Chamar mais» enquanto houver lugares e «Começar» (com 2 ou
/// mais) para quem manda na sala; os outros vêem «À espera de …».
class _Botoes extends StatelessWidget {
  const _Botoes({
    required this.sala,
    required this.anfitriao,
    required this.onChamar,
    required this.onComecar,
  });

  final Sala sala;

  /// O nome de quem manda na sala.
  final String anfitriao;
  final VoidCallback onChamar;
  final VoidCallback onComecar;

  @override
  Widget build(BuildContext context) {
    final principal = sala.souAnfitriao
        ? Botao(
            'Começar',
            relevo: true,
            onTap: sala.podeComecar ? onComecar : null,
          )
        : Botao('À espera de $anfitriao', onTap: null);
    if (sala.cheia) return principal;
    return Row(
      children: [
        Expanded(child: Botao.suave('Chamar mais', onTap: onChamar)),
        const SizedBox(width: 12),
        Expanded(child: principal),
      ],
    );
  }
}

/// Quem criou a sala fechou-a (ou o código já não existe).
class _SalaFechada extends StatelessWidget {
  const _SalaFechada();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Imagem('masc_pensa.png', largura: 120, altura: 120),
        SizedBox(height: 16),
        TituloEcra('Esta sala já fechou', centrado: true),
        SizedBox(height: 8),
        SubtituloEcra(
          'Cria outra ou entra com um código novo.',
          centrado: true,
        ),
      ],
    );
  }
}
