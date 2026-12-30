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

/// Uma sessão de estudo. Continua um documento por acabar; um acabado
/// começa de novo. Em «Marrar as que falhei» só aparecem as erradas e as
/// respostas não mudam o documento. Cada resposta corrigida conta no
/// registo do dia (Progresso).
class ControladorEstudo extends AsyncNotifier<SessaoEstudo> {
  ControladorEstudo(this.pedido);

  final PedidoSessao pedido;

  /// Para o «6 minutos» do resultado.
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
      marcasAntes: [
        for (final p in documento.ativas) ?documento.respostas[p.id],
      ],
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

  /// «Confirmar» ou «Comparar com o documento». Pode falhar (sem rede): a
  /// sessão fica como estava, para tentar outra vez. A que volta no fim
  /// não conta.
  Future<void> verificar() async {
    final sessao = _sessao;
    if (sessao == null || !sessao.podeVerificar || _aVerificar) return;
    _aVerificar = true;
    try {
      final pergunta = sessao.atual;
      final contar = !pedido.revisao && !sessao.repeticao;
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
      if (!sessao.repeticao) {
        unawaited(ref.read(registoProvider.notifier).registar(certa: certa));
      }
    } finally {
      _aVerificar = false;
    }
  }

  void seguinte() {
    final sessao = _sessao;
    if (sessao != null) state = AsyncData(sessao.seguinte());
  }

  /// «É ofensiva»: a pergunta sai logo e deixa de contar no documento.
  Future<void> esconder() async {
    final sessao = _sessao;
    if (sessao == null || sessao.terminada) return;
    final pergunta = sessao.atual;
    state = AsyncData(sessao.saltar());
    await _repositorio.reportar(
      pedido.documento,
      pergunta.id,
      MotivoReporte.ofensivo,
    );
    if (ref.mounted) ref.invalidate(documentosProvider);
  }

  /// «Não concordo com a correcção»: conta como certa e fica registado.
  Future<void> discordar() async {
    final sessao = _sessao;
    final correcao = sessao?.correcaoAberta;
    if (sessao == null || correcao == null || correcao.certa) return;
    state = AsyncData(sessao.discordar());
    await _repositorio.discordar(pedido.documento, sessao.atual.id);
    if (ref.mounted) ref.invalidate(documentosProvider);
  }

  /// As dicas que ainda há hoje.
  int get dicasHoje => _repositorio.dicasHoje;

  /// «Pedir dica»: gasta uma das 3 do dia.
  Future<void> pedirDica() async {
    final sessao = _sessao;
    if (sessao == null || sessao.terminada || sessao.dica != null) return;
    final dica = await _repositorio.pedirDica(
      pedido.documento,
      sessao.atual.id,
    );
    final agora = _sessao;
    if (dica == null || agora == null || !ref.mounted) return;
    state = AsyncData(agora.comDica(dica));
  }

  /// O fim da sessão (`11-resultado`): uma marca por pergunta e as que
  /// falhou nesta sessão.
  Future<ResultadoEstudo> terminar() async {
    final sessao = _sessao;
    if (sessao == null) throw StateError('A sessão não começou.');
    final certas = sessao.resultados.where((c) => c).length;
    final resultado = ResultadoEstudo(
      documento: pedido.documento,
      marcas: sessao.marcas,
      falhadas: sessao.falhadas,
      xp: certas * RegrasEstudo.xpPorCerta,
      tempo: ref.read(relogioProvider)().difference(_inicio),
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
