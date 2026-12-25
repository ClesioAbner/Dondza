import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_envio.dart';
import 'domain/documento.dart';
import 'domain/estudo.dart';
import 'widgets/cartao_documento.dart';
import 'widgets/redirecionar.dart';

/// Opcoes («Criar perguntas»): o documento escolhido, o tipo de pergunta e
/// quantas. Enquanto o documento se lê, o cartão diz «A ler…» e «Gerar
/// perguntas» espera. Se não se consegue ler, abre o ErroFicheiro ou o
/// ErroScan.
class EcraOpcoes extends ConsumerStatefulWidget {
  const EcraOpcoes({super.key});

  @override
  ConsumerState<EcraOpcoes> createState() => _EstadoOpcoes();
}

class _EstadoOpcoes extends ConsumerState<EcraOpcoes> {
  var _tipo = TipoPergunta.escolhaMultipla;
  var _quantidade = RegrasEstudo.quantidadeInicial;

  /// O erro já abriu o seu ecrã.
  var _erroMostrado = false;

  void _mostrarErro(Object erro) {
    if (_erroMostrado) return;
    _erroMostrado = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.pushReplacement(Rotas.estudoErro(scan: erro is PdfSemTexto));
      ref.read(envioProvider.notifier).limpar();
    });
  }

  void _gerar() {
    ref
        .read(envioProvider.notifier)
        .pedir(PedidoPerguntas(tipo: _tipo, quantidade: _quantidade));
    unawaited(context.push(Rotas.estudoGerar));
  }

  @override
  Widget build(BuildContext context) {
    final envio = ref.watch(envioProvider);
    if (envio == null) {
      // Sem documento (a app voltou a abrir aqui): volta a Estudar.
      return _erroMostrado
          ? const SizedBox.shrink()
          : const Redirecionar(Rotas.estudar);
    }
    if (envio.leitura case AsyncError(:final error)) _mostrarErro(error);
    final lido = envio.leitura.value;

    return EcraPasso(
      titulo: 'Criar perguntas',
      onVoltar: () => context.popOrGo(Rotas.estudar),
      filhos: [
        const SizedBox(height: 10),
        CartaoDocumento(
          titulo: envio.ficheiro.nome,
          detalhe: lido?.detalhe ?? 'A ler o documento…',
          lido: lido != null,
        ).entrar(context),
        const SizedBox(height: 18),
        const _Rotulo('Tipo de pergunta'),
        const SizedBox(height: 10),
        for (final (i, tipo) in TipoPergunta.values.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          BotaoEscolha(
            tipo.texto,
            escolhido: tipo == _tipo,
            onTap: () => setState(() => _tipo = tipo),
          ),
        ],
        const SizedBox(height: 18),
        const _Rotulo('Quantas'),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final (i, quantas) in RegrasEstudo.quantidades.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: BotaoEscolha(
                  '$quantas',
                  escolhido: quantas == _quantidade,
                  onTap: () => setState(() => _quantidade = quantas),
                ),
              ),
            ],
          ],
        ),
        const Spacer(),
        const SizedBox(height: 16),
      ],
      rodape: Botao(
        'Gerar perguntas',
        relevo: true,
        onTap: lido == null ? null : _gerar,
      ),
    );
  }
}

/// «Tipo de pergunta», «Quantas»: 13, peso 700, cor secundária.
class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        texto,
        style: Letra.contador.copyWith(color: Cor.textoSecundario),
      ),
    );
  }
}
