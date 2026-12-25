import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_estudo.dart';
import 'domain/estudo.dart';
import 'widgets/cartao_documento.dart';
import 'widgets/folhas_estudo.dart';

/// Estudar: os documentos enviados e «Enviar documento». Sem nenhum ainda,
/// o EstudarVazio.
///
/// Um documento apaga-se arrastando o cartão para a esquerda (ou pela
/// acção do leitor de ecrã), com confirmação.
class EcraEstudar extends ConsumerWidget {
  const EcraEstudar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentos = ref.watch(documentosProvider);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Margem.abas, 4, Margem.abas, 12),
        child: switch (documentos) {
          AsyncData(:final value) when value.isEmpty => const _Vazio(),
          AsyncData(:final value) => _Lista(documentos: value),
          AsyncError() => _ComTitulo(
            ErroCarregar(onTentar: () => ref.invalidate(documentosProvider)),
          ),
          _ => const _ComTitulo(ACarregar()),
        },
      ),
    );
  }
}

/// O título e, por baixo, [conteudo] (a carregar, erro).
class _ComTitulo extends StatelessWidget {
  const _ComTitulo(this.conteudo);

  final Widget conteudo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloAba('Estudar'),
        Expanded(child: conteudo),
      ],
    );
  }
}

/// O botão de baixo das duas versões.
class _BotaoEnviar extends ConsumerWidget {
  const _BotaoEnviar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Botao(
      'Enviar documento',
      relevo: true,
      onTap: () => enviarDocumento(context, ref),
    );
  }
}

class _Lista extends ConsumerStatefulWidget {
  const _Lista({required this.documentos});

  final List<DocumentoEstudo> documentos;

  @override
  ConsumerState<_Lista> createState() => _EstadoLista();
}

class _EstadoLista extends ConsumerState<_Lista> {
  /// Os apagados saem logo da lista, antes de a lista nova chegar.
  final _apagados = <String>{};

  /// Os cartões entram um a um (`--d: .1s`, `.16s`, …).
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
              style: Letra.corpo.copyWith(fontSize: 14, height: 1.55),
            ),
          ),
          Botao(
            'Apagar',
            relevo: true,
            onTap: () => Navigator.of(context).pop(true),
          ),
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
    final documentos = [
      for (final d in widget.documentos)
        if (!_apagados.contains(d.id)) d,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloAba('Estudar'),
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            'Transforma os teus apontamentos em perguntas.',
            style: Letra.apoio.copyWith(fontSize: 14),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              for (final (i, documento) in documentos.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _Documento(
                    documento: documento,
                    onApagar: () => _apagar(documento),
                    confirmar: _confirmar,
                  ).entrar(context, atraso: _atraso + _passo * i),
                ),
            ],
          ),
        ),
        const _BotaoEnviar(),
      ],
    );
  }
}

/// Um cartão de documento que se arrasta para apagar.
class _Documento extends StatelessWidget {
  const _Documento({
    required this.documento,
    required this.onApagar,
    required this.confirmar,
  });

  final DocumentoEstudo documento;
  final VoidCallback onApagar;
  final Future<bool> Function() confirmar;

  @override
  Widget build(BuildContext context) {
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
          decoration: BoxDecoration(
            color: CorExtra.tijolo,
            borderRadius: BorderRadius.circular(Raio.cartao),
          ),
          child: Text(
            'Apagar',
            style: Letra.seccao.copyWith(color: CorExtra.branco),
          ),
        ),
        child: CartaoDocumento(
          titulo: documento.titulo,
          detalhe: documento.detalhe,
          onTap: () => unawaited(context.push(Rotas.estudoDoc(documento.id))),
        ),
      ),
    );
  }
}

/// EstudarVazio: ainda sem documentos.
class _Vazio extends StatelessWidget {
  const _Vazio();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TituloAba('Estudar'),
        Expanded(
          child: LayoutBuilder(
            builder: (context, limites) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: limites.maxHeight),
                child: const Center(
                  child: BlocoMascote(
                    imagem: 'masc_le.png',
                    tamanho: 190,
                    titulo: 'Ainda sem documentos',
                    texto:
                        'Envia um PDF ou DOCX e recebe perguntas sobre a '
                        'matéria.',
                  ),
                ),
              ),
            ),
          ),
        ),
        const _BotaoEnviar(),
      ],
    );
  }
}
