import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import 'controlador_criacao.dart';
import 'data/repositorio_estudo.dart';
import 'domain/estudo.dart';
import 'widgets/apontamentos.dart';
import 'widgets/cartao_enviar.dart';
import 'widgets/esqueleto_documentos.dart';
import 'widgets/folhas_estudo.dart';
import 'widgets/linha_documento.dart';

/// Estudar: o cartão «Enviar PDF ou Word» e os documentos, o mais recente
/// primeiro. Sem documentos, a lista desaparece.
///
/// Um documento apaga-se arrastando a linha para a esquerda (ou pela
/// acção do leitor de ecrã), com confirmação.
class EcraEstudar extends ConsumerWidget {
  const EcraEstudar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentos = ref.watch(documentosProvider);
    final criacao = ref.watch(controladorCriacaoProvider);
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          Margem.abas,
          4,
          Margem.abas,
          MenuDondza.espacoFim(context),
        ),
        children: [
          Semantics(
            header: true,
            child: Text(
              'Estudar',
              style: context.letra.tituloAba.copyWith(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.2,
              ),
            ),
          ),
          const SizedBox(height: 24),
          CartaoEnviar(onTap: () => enviarDocumento(context, ref))
              .entrar(context),
          ...switch (documentos) {
            AsyncData(:final value) => [
              if (value.isNotEmpty || criacao is ACriar || criacao is Falhou)
                _Lista(documentos: value, criacao: criacao),
            ],
            AsyncError() => [
              const SizedBox(height: 32),
              ErroCarregar(onTentar: () => ref.invalidate(documentosProvider)),
            ],
            _ => [const EsqueletoDocumentos()],
          },
        ],
      ),
    );
  }
}

class _Lista extends ConsumerStatefulWidget {
  const _Lista({required this.documentos, required this.criacao});

  final List<DocumentoEstudo> documentos;

  /// Uma sessão a ser criada (ou que falhou): fica no cimo da lista.
  final Criacao? criacao;

  @override
  ConsumerState<_Lista> createState() => _EstadoLista();
}

class _EstadoLista extends ConsumerState<_Lista> {
  /// Os apagados saem logo da lista, antes de a lista nova chegar.
  final _apagados = <String>{};

  /// As linhas entram uma a uma (`--d: .1s`, `.16s`, …).
  static const _atraso = Duration(milliseconds: 100);
  static const _passo = Duration(milliseconds: 60);

  Future<bool> _confirmar() async {
    final apagar = await abrirFolha<bool>(
      context,
      titulo: 'Apagar documento?',
      conteudo: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            child: Text(
              'O documento e as perguntas dele deixam de existir.',
              style: context.letra.corpo.copyWith(fontSize: 14, height: 1.55),
            ),
          ),
          Botao('Apagar', onTap: () => Navigator.of(context).pop(true)),
          const SizedBox(height: 4),
          Botao.texto('Cancelar', onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
    return apagar ?? false;
  }

  Future<void> _apagar(DocumentoEstudo documento) async {
    setState(() => _apagados.add(documento.id));
    try {
      await ref.read(repositorioEstudoProvider).apagar(documento.id);
    } on Object {
      if (mounted) {
        setState(() => _apagados.remove(documento.id));
        avisarFalha(context, 'Não foi possível apagar. Tenta outra vez.');
      }
      return;
    }
    ref.invalidate(documentosProvider);
  }

  @override
  Widget build(BuildContext context) {
    final agora = ref.watch(relogioProvider)();
    final criacao = widget.criacao;
    final linhas = <Widget>[
      if (criacao is ACriar || criacao is Falhou) _EmCriacao(criacao!),
      for (final documento in widget.documentos)
        if (!_apagados.contains(documento.id))
          _Documento(
            documento: documento,
            agora: agora,
            onApagar: () => _apagar(documento),
            confirmar: _confirmar,
          ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 36),
        Semantics(
          header: true,
          child: Text(
            'Os teus documentos',
            style: context.letra.titulo.copyWith(fontSize: 22),
          ),
        ),
        const SizedBox(height: 16),
        for (final (i, linha) in linhas.indexed) ...[
          Divider(height: 1, color: context.cores.linha),
          linha.entrar(context, atraso: _atraso + _passo * i),
        ],
      ],
    );
  }
}

/// A altura de cada linha da lista (`87px`).
const _alturaLinha = 87.0;

/// Uma linha de documento que se arrasta para apagar. À direita, o anel
/// da última sessão; sem sessão acabada, «Começar» ou «Continuar».
class _Documento extends StatelessWidget {
  const _Documento({
    required this.documento,
    required this.agora,
    required this.onApagar,
    required this.confirmar,
  });

  final DocumentoEstudo documento;
  final DateTime agora;
  final VoidCallback onApagar;
  final Future<bool> Function() confirmar;

  @override
  Widget build(BuildContext context) {
    final detalhe = documento.detalheLista(agora);
    final percentagem = documento.percentagem;
    final acao = documento.respondidas == 0 ? 'Começar' : 'Continuar';
    return Semantics(
      customSemanticsActions: {
        const CustomSemanticsAction(label: 'Apagar documento'): () async {
          if (await confirmar()) onApagar();
        },
      },
      child: Dismissible(
        key: ValueKey(documento.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => confirmar(),
        onDismissed: (_) => onApagar(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          color: CorExtra.tijolo,
          child: Text(
            'Apagar',
            style: context.letra.seccao.copyWith(color: CorExtra.branco),
          ),
        ),
        child: Tocavel(
          onTap: () => unawaited(context.push(Rotas.estudoDoc(documento.id))),
          rotulo: [
            documento.titulo,
            detalhe,
            if (percentagem != null) '$percentagem% certas' else acao,
          ].join('. '),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _alturaLinha),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: LinhaDocumento(
                titulo: documento.titulo,
                detalhe: detalhe,
                direita: percentagem != null
                    ? AnelPercentagem(percentagem)
                    : _Acao(acao),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sessão que ainda se está a criar (ou que falhou): abre A criar.
class _EmCriacao extends StatelessWidget {
  const _EmCriacao(this.criacao);

  final Criacao criacao;

  @override
  Widget build(BuildContext context) {
    final falhou = criacao is Falhou;
    final detalhe = falhou ? 'Não foi possível criar' : 'A criar as perguntas…';
    final titulo = tituloDoFicheiro(criacao.lido.nome);
    return Tocavel(
      onTap: () => unawaited(context.push(Rotas.estudoCriar)),
      rotulo: '$titulo. $detalhe',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _alturaLinha),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: LinhaDocumento(
            titulo: titulo,
            detalhe: detalhe,
            direita: falhou
                ? const _Acao('Ver')
                : SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: context.cores.verde,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// «Começar», «Continuar»: texto verde à direita.
class _Acao extends StatelessWidget {
  const _Acao(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: context.letra.botao.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: context.cores.verdeEscuro,
      ),
    );
  }
}
