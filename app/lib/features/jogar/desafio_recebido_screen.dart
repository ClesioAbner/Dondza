import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import 'controlador_duelo.dart';
import 'data/repositorio_amigos.dart';
import 'domain/duelo.dart';
import 'widgets/avatar_jogador.dart';

/// Desafio recebido (`6-jogar/5-desafio-recebido`): abre pela notificação
/// e por cima de Jogar, enquanto houver um desafio por responder. Quem
/// desafiou, a frase dele, «10 perguntas misturadas» e até quando o
/// desafio espera. «Aceitar» começa as mesmas 10 perguntas; «Agora não»
/// recusa sem avisar o outro; o × fecha sem responder.
class EcraDesafioRecebido extends ConsumerStatefulWidget {
  const EcraDesafioRecebido({super.key, required this.id});

  final String id;

  @override
  ConsumerState<EcraDesafioRecebido> createState() => _EstadoRecebido();
}

class _EstadoRecebido extends ConsumerState<EcraDesafioRecebido> {
  var _aResponder = false;

  void _fechar() => context.voltarOuIr(Rotas.jogar);

  Future<void> _aceitar(Desafio desafio) async {
    setState(() => _aResponder = true);
    try {
      final pronto = await ref
          .read(controladorDueloProvider.notifier)
          .comecarDesafio(desafio);
      if (!mounted) return;
      if (pronto) {
        context.go(Rotas.duelo);
      } else {
        setState(() => _aResponder = false);
      }
    } on Object {
      _falhou();
    }
  }

  Future<void> _recusar(Desafio desafio) async {
    setState(() => _aResponder = true);
    try {
      await ref.read(repositorioAmigosProvider).recusar(desafio.id);
      ref.invalidate(desafiosRecebidosProvider);
      if (mounted) _fechar();
    } on Object {
      _falhou();
    }
  }

  void _falhou() {
    if (!mounted) return;
    setState(() => _aResponder = false);
    avisarFalha(context, 'Sem internet. Tenta outra vez.');
  }

  @override
  Widget build(BuildContext context) {
    final recebidos = ref.watch(desafiosRecebidosProvider);
    final desafio = recebidos.value
        ?.where((d) => d.id == widget.id)
        .firstOrNull;
    if (recebidos.hasError) {
      return EcraPasso(
        onVoltar: _fechar,
        iconeTopo: Icones.fechar,
        rotuloTopo: 'Fechar',
        filhos: [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(desafiosRecebidosProvider),
            ),
          ),
        ],
      );
    }
    if (desafio == null) {
      final aCarregar = recebidos.isLoading;
      return EcraPasso(
        onVoltar: _fechar,
        iconeTopo: Icones.fechar,
        rotuloTopo: 'Fechar',
        filhos: [
          if (aCarregar)
            const Expanded(child: ACarregar())
          else ...[
            const Spacer(),
            const TituloEcra('Este desafio já acabou', centrado: true),
            const SizedBox(height: 8),
            const SubtituloEcra(
              'Passaram as 24 horas ou já respondeste.',
              centrado: true,
            ),
            const Spacer(),
          ],
        ],
        rodape: aCarregar
            ? null
            : Botao('Voltar a Jogar', onTap: () => context.go(Rotas.jogar)),
      );
    }

    final agora = ref.watch(relogioProvider)();
    final nome = desafio.amigo.nome;
    return EcraPasso(
      onVoltar: _fechar,
      iconeTopo: Icones.fechar,
      rotuloTopo: 'Fechar',
      filhos: [
        const SizedBox(height: 66),
        Center(child: AvatarJogador(desafio.amigo, tamanho: 136)),
        const SizedBox(height: 26),
        Semantics(
          header: true,
          child: Text(
            '$nome\ndesafiou-te',
            textAlign: TextAlign.center,
            style: context.letra.pergunta.copyWith(
              fontSize: 36,
              height: 1.05,
              letterSpacing: -1.2,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '«${desafio.frase}»',
          textAlign: TextAlign.center,
          style: context.letra.titulo.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '${RegrasDuelo.perguntas} perguntas misturadas.\n'
          'Tens até ${RegrasDesafio.prazo(desafio.prazo, agora)}.',
          textAlign: TextAlign.center,
          style: context.letra.corpo.copyWith(
            fontSize: 17,
            height: 1.35,
            color: context.cores.textoSecundario,
          ),
        ),
        const Spacer(),
      ],
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao('Aceitar', onTap: _aResponder ? null : () => _aceitar(desafio)),
          const SizedBox(height: 6),
          Botao.texto(
            'Agora não',
            onTap: _aResponder ? null : () => _recusar(desafio),
          ),
        ],
      ),
    );
  }
}
