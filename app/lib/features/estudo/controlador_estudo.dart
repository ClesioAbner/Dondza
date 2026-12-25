import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/relogio.dart';
import '../progresso/controlador_registo.dart';
import 'data/repositorio_estudo.dart';
import 'domain/estudo.dart';
import 'domain/sessao_estudo.dart';

/// Que sessão abrir: o documento e se é «Rever erros».
typedef PedidoSessao = ({String documento, bool revisao});

/// O documento já não existe (foi apagado).
class DocumentoInexistente implements Exception {
  const DocumentoInexistente();
}

/// Uma sessão de estudo (QuizDoc, Aberta). Continua um documento por
/// acabar; um acabado começa de novo. Em «Rever erros» só aparecem as
/// erradas e as respostas não mudam o documento. Cada resposta corrigida
/// conta no registo do dia (Progresso).
class ControladorEstudo extends AsyncNotifier<SessaoEstudo> {
  ControladorEstudo(this.pedido);

  final PedidoSessao pedido;

  /// Para o «tempo» do FimEstudo.
  late DateTime _inicio;

  /// Uma correcção a caminho: outro toque não manda outra.
  bool _aVerificar = false;

  RepositorioEstudo get _repositorio => ref.read(repositorioEstudoProvider);

  @override
  Future<SessaoEstudo> build() async {
    _inicio = ref.read(relogioProvider)();
    var documento = await _repositorio.documento(pedido.documento);
    if (documento == null) throw const DocumentoInexistente();
    if (pedido.revisao) {
      return SessaoEstudo(documento: documento, perguntas: documento.erradas);
    }
    if (documento.terminado) {
      documento = await _repositorio.recomecar(documento.id);
      ref.invalidate(documentosProvider);
    }
    return SessaoEstudo(
      documento: documento,
      perguntas: documento.porResponder,
      antes: documento.respondidas,
    );
  }

  SessaoEstudo? get _sessao => state.value;

  void escolher(int opcao) {
    final sessao = _sessao;
    if (sessao == null || _aVerificar) return;
    state = AsyncData(sessao.escolher(opcao));
  }

  void escrever(String texto) {
    final sessao = _sessao;
    if (sessao == null || _aVerificar) return;
    state = AsyncData(sessao.escrever(texto));
  }

  /// «Verificar» ou «Comparar resposta». Pode falhar (sem rede): a sessão
  /// fica como estava, para tentar outra vez.
  Future<void> verificar() async {
    final sessao = _sessao;
    if (sessao == null || !sessao.podeVerificar || _aVerificar) return;
    _aVerificar = true;
    try {
      final pergunta = sessao.atual;
      final contar = !pedido.revisao;
      final SessaoEstudo corrigida;
      final bool certa;
      if (pergunta.aberta) {
        final correcao = await _repositorio.comparar(
          pedido.documento,
          pergunta.id,
          sessao.texto,
          contar: contar,
        );
        corrigida = sessao.corrigirAberta(correcao);
        certa = correcao.certa;
      } else {
        final correcao = await _repositorio.verificar(
          pedido.documento,
          pergunta.id,
          sessao.escolhida!,
          contar: contar,
        );
        corrigida = sessao.corrigir(correcao);
        certa = correcao.certa;
      }
      if (!ref.mounted) return;
      state = AsyncData(corrigida);
      // Estudar mostra logo o documento como ficou.
      if (contar) ref.invalidate(documentosProvider);
      unawaited(ref.read(registoProvider.notifier).registar(certa: certa));
    } finally {
      _aVerificar = false;
    }
  }

  void seguinte() {
    final sessao = _sessao;
    if (sessao != null) state = AsyncData(sessao.seguinte());
  }

  /// Depois de reportar: a pergunta sai e passa-se à seguinte.
  void saltar() {
    final sessao = _sessao;
    if (sessao != null) state = AsyncData(sessao.saltar());
  }

  /// O fim do estudo (FimEstudo). Num documento conta tudo o que se
  /// respondeu nele; em «Rever erros», só esta sessão.
  Future<ResultadoEstudo> terminar() async {
    final sessao = _sessao;
    if (sessao == null) throw StateError('A sessão não começou.');
    final documento = pedido.revisao
        ? null
        : await _repositorio.documento(pedido.documento);
    final erradas = sessao.respondidas - sessao.certas;
    final resultado = ResultadoEstudo(
      documento: pedido.documento,
      certas: documento?.certas ?? sessao.certas,
      total: documento?.ativas.length ?? sessao.respondidas,
      xp: sessao.certas * RegrasEstudo.xpPorCerta,
      tempo: ref.read(relogioProvider)().difference(_inicio),
      temErros: documento == null ? erradas > 0 : documento.erradas.isNotEmpty,
    );
    ref.read(fimEstudoProvider.notifier).mostrar(resultado);
    ref.invalidate(documentosProvider);
    return resultado;
  }
}

/// Recomeça sempre que se sai do estudo.
final controladorEstudoProvider = AsyncNotifierProvider.autoDispose
    .family<ControladorEstudo, SessaoEstudo, PedidoSessao>(
      ControladorEstudo.new,
      retry: (_, _) => null,
    );

/// O último estudo acabado, para o FimEstudo.
class ControladorFimEstudo extends Notifier<ResultadoEstudo?> {
  @override
  ResultadoEstudo? build() => null;

  void mostrar(ResultadoEstudo resultado) => state = resultado;
}

final fimEstudoProvider =
    NotifierProvider<ControladorFimEstudo, ResultadoEstudo?>(
      ControladorFimEstudo.new,
    );
