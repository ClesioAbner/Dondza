import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_criacao.dart';
import 'controlador_envio.dart';
import 'data/primeira_pagina.dart';
import 'data/repositorio_estudo.dart';
import 'domain/documento.dart';
import 'domain/estudo.dart';
import 'widgets/folhas_estudo.dart';
import 'widgets/linha_documento.dart';
import 'widgets/redirecionar.dart';
import 'widgets/regua.dart';

/// Nova sessão: o documento escolhido («Trocar»), quantas perguntas (o
/// número, − e + e a régua mostram sempre o mesmo) e «Como respondes».
///
/// O máximo é o que o documento aguenta ([RegrasEstudo.maximoPara]).
/// Começa na última escolha, ou em 10. Enquanto o documento se lê, espera;
/// se não se consegue ler, abre o ErroFicheiro com o porquê.
class EcraNovaSessao extends ConsumerStatefulWidget {
  const EcraNovaSessao({super.key});

  @override
  ConsumerState<EcraNovaSessao> createState() => _EstadoNovaSessao();
}

class _EstadoNovaSessao extends ConsumerState<EcraNovaSessao> {
  /// O que se escolheu aqui; `null` enquanto vale a última vez.
  TipoPergunta? _tipo;
  int? _quantidade;

  /// Este ecrã já deu lugar a outro (o erro ou A criar).
  var _saiu = false;

  void _mostrarErro(Object erro) {
    if (_saiu) return;
    _saiu = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final envio = ref.read(envioProvider);
      // Só de fotografias: o erro mostra a primeira, desfocada.
      ref
          .read(pdfIlegivelProvider.notifier)
          .guardar(erro is PdfSemTexto ? envio?.ficheiro.bytes : null);
      context.pushReplacement(
        Rotas.estudoErro(
          erro is ErroDocumento ? erro.problema : ProblemaFicheiro.outro,
          nome: envio?.ficheiro.nome,
          paginas: erro is PdfSemTexto ? erro.paginas : null,
        ),
      );
      ref.read(envioProvider.notifier).limpar();
    });
  }

  void _criar(DocumentoLido lido, PedidoPerguntas pedido) {
    _saiu = true;
    unawaited(ref.read(repositorioEstudoProvider).lembrar(pedido));
    unawaited(
      ref.read(controladorCriacaoProvider.notifier).criar(lido, pedido),
    );
    ref.read(envioProvider.notifier).limpar();
    context.pushReplacement(Rotas.estudoCriar);
  }

  @override
  Widget build(BuildContext context) {
    final envio = ref.watch(envioProvider);
    if (envio == null) {
      // Sem documento (a app voltou a abrir aqui): volta a Estudar.
      return _saiu
          ? const SizedBox.shrink()
          : const Redirecionar(Rotas.estudar);
    }
    if (envio.leitura case AsyncError(:final error)) _mostrarErro(error);
    final lido = envio.leitura.value;
    final ultimo = ref.watch(repositorioEstudoProvider).ultimoPedido;
    final tipo = _tipo ?? ultimo?.tipo ?? TipoPergunta.escolhaMultipla;

    final maximo = lido == null
        ? null
        : RegrasEstudo.maximoPara(lido.totalPaginas);
    final quantidade = maximo == null
        ? null
        : _quantidade?.clamp(1, maximo) ??
              RegrasEstudo.quantidadeParaComecar(
                maximo,
                ultima: ultimo?.quantidade,
              );

    final aLer = maximo == null || quantidade == null;
    final ecra = EcraPasso(
      titulo: 'Nova sessão',
      onVoltar: () => context.voltarOuIr(Rotas.estudar),
      filhos: [
        const SizedBox(height: 8),
        LinhaDocumento(
          titulo: tituloDoFicheiro(envio.ficheiro.nome),
          detalhe: lido?.detalhe ?? 'A ler o documento…',
          direita: _Trocar(
            onTap: () =>
                enviarDocumento(context, ref, abrir: AbrirSessao.ficar),
          ),
        ).entrar(context),
        const SizedBox(height: 32),
        const _Titulo('Quantas perguntas queres?', tamanho: 26),
        const SizedBox(height: 18),
        if (aLer) ...[
          // A ler o documento: os títulos ficam; o número, a régua e as
          // maneiras de responder vão em cinzento.
          const _EsqueletoQuantas(),
          const SizedBox(height: 36),
          const _Titulo('Como respondes', tamanho: 22),
          const SizedBox(height: 14),
          const EsqueletoSegmentos(3, claro: true),
          const Spacer(),
        ] else ...[
          _Quantas(
            valor: quantidade,
            maximo: maximo,
            onMudar: (valor) => setState(() => _quantidade = valor),
          ),
          const SizedBox(height: 36),
          const _Titulo('Como respondes', tamanho: 22),
          const SizedBox(height: 14),
          Segmentos.claro(
            opcoes: [for (final t in TipoPergunta.values) Segmento(t.texto)],
            escolhida: tipo.index,
            onEscolher: (i) => setState(() => _tipo = TipoPergunta.values[i]),
          ),
          const Spacer(),
        ],
        const SizedBox(height: 24),
      ],
      rodape: Botao(
        RegrasEstudo.botaoCriar(quantidade ?? RegrasEstudo.quantidadeInicial),
        onTap: lido == null || quantidade == null
            ? null
            : () => _criar(
                lido,
                PedidoPerguntas(tipo: tipo, quantidade: quantidade),
              ),
      ),
    );
    return aLer ? ZonaEsqueleto(child: ecra) : ecra;
  }
}

/// O número, os botões − e +, o tempo e a régua a carregar.
class _EsqueletoQuantas extends StatelessWidget {
  const _EsqueletoQuantas();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(
          height: 132,
          child: Row(
            children: [
              Esqueleto(
                largura: _BotaoPasso._lado,
                altura: _BotaoPasso._lado,
                raio: Raio.cartao,
              ),
              Expanded(
                child: Center(
                  child: Esqueleto(largura: 130, altura: 104, raio: 24),
                ),
              ),
              Esqueleto(
                largura: _BotaoPasso._lado,
                altura: _BotaoPasso._lado,
                raio: Raio.cartao,
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        Esqueleto.linha(largura: 150),
        SizedBox(height: 22),
        Esqueleto(altura: 76, raio: Raio.cartao),
      ],
    );
  }
}

/// Por baixo de «Quantas perguntas queres?»: o número grande entre − e +,
/// o tempo e a régua.
class _Quantas extends StatelessWidget {
  const _Quantas({
    required this.valor,
    required this.maximo,
    required this.onMudar,
  });

  final int valor;
  final int maximo;
  final ValueChanged<int> onMudar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _BotaoPasso(
              icone: Icones.menos,
              rotulo: 'Menos uma pergunta',
              onTap: valor > 1 ? () => onMudar(valor - 1) : null,
            ),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  '$valor',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: context.letra.tituloAba.copyWith(
                    fontSize: 132,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    letterSpacing: -6,
                  ),
                ),
              ),
            ),
            _BotaoPasso(
              icone: Icones.mais,
              rotulo: 'Mais uma pergunta',
              onTap: valor < maximo ? () => onMudar(valor + 1) : null,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          RegrasEstudo.tempoPara(valor),
          textAlign: TextAlign.center,
          style: context.letra.corpo.copyWith(fontSize: 17, height: 1.3),
        ),
        const SizedBox(height: 18),
        Regua(valor: valor, maximo: maximo, onMudar: onMudar),
      ],
    );
  }
}

/// − e +: quadrados brancos de 58; apagados no limite.
class _BotaoPasso extends StatelessWidget {
  const _BotaoPasso({
    required this.icone,
    required this.rotulo,
    required this.onTap,
  });

  final String icone;
  final String rotulo;
  final VoidCallback? onTap;

  static const _lado = 58.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.4 : 1,
        duration: context.semMovimento ? Duration.zero : Movimento.transicao,
        child: Container(
          width: _lado,
          height: _lado,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.cores.cartao,
            borderRadius: BorderRadius.circular(Raio.cartao),
            boxShadow: Sombra.cartao,
          ),
          child: Icone(
            icone,
            cor: context.cores.texto,
            tamanho: 26,
            espessura: 3,
          ),
        ),
      ),
    );
  }
}

/// «Trocar»: escolhe outro ficheiro sem sair da Nova sessão.
class _Trocar extends StatelessWidget {
  const _Trocar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Trocar de ficheiro',
      child: SizedBox(
        height: Altura.toque,
        child: Center(
          widthFactor: 1,
          child: Text(
            'Trocar',
            style: context.letra.botao.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: context.cores.verdeEscuro,
            ),
          ),
        ),
      ),
    );
  }
}

/// Os títulos da Nova sessão: peso 900, apertados.
class _Titulo extends StatelessWidget {
  const _Titulo(this.texto, {required this.tamanho});

  final String texto;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        texto,
        style: context.letra.titulo.copyWith(
          fontSize: tamanho,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.9,
        ),
      ),
    );
  }
}
