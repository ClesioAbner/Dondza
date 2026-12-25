import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/leitor_documentos.dart';
import 'data/repositorio_estudo.dart';
import 'data/seletor_ficheiros.dart';
import 'domain/documento.dart';
import 'domain/estudo.dart';

/// Um documento a caminho das perguntas: escolhido em Enviar, lido no
/// telemóvel e, depois de Opcoes, com o [pedido].
class Envio {
  const Envio({required this.ficheiro, required this.leitura, this.pedido});

  final FicheiroEscolhido ficheiro;

  /// A ler; o texto lido; ou [FicheiroInvalido] / [PdfSemTexto].
  final AsyncValue<DocumentoLido> leitura;
  final PedidoPerguntas? pedido;
}

/// Enviar → Opcoes → Gerar. Guarda o documento entre os três ecrãs.
class ControladorEnvio extends Notifier<Envio?> {
  @override
  Envio? build() => null;

  /// Abre o selector do Android e começa a ler o ficheiro escolhido.
  /// `false` se o aluno voltou atrás sem escolher.
  Future<bool> escolher() async {
    final ficheiro = await ref.read(seletorFicheirosProvider).escolher();
    if (ficheiro == null || !ref.mounted) return false;
    state = Envio(ficheiro: ficheiro, leitura: const AsyncLoading());
    unawaited(_ler(ficheiro));
    return true;
  }

  Future<void> _ler(FicheiroEscolhido ficheiro) async {
    final leitura = await AsyncValue.guard(
      () => ref.read(leitorDocumentosProvider).ler(ficheiro),
    );
    // Outro ficheiro escolhido entretanto: esta leitura já não conta.
    if (!ref.mounted || state?.ficheiro != ficheiro) return;
    state = Envio(ficheiro: ficheiro, leitura: leitura);
  }

  /// «Gerar perguntas»: guarda o que se pediu em Opcoes.
  void pedir(PedidoPerguntas pedido) {
    final envio = state;
    if (envio == null) return;
    state = Envio(
      ficheiro: envio.ficheiro,
      leitura: envio.leitura,
      pedido: pedido,
    );
  }

  /// Fim do envio (perguntas prontas, «Cancelar» ou erro).
  void limpar() => state = null;
}

/// Gerar abriu sem documento (a app voltou a abrir nele).
class SemEnvio implements Exception {
  const SemEnvio();
}

final envioProvider = NotifierProvider<ControladorEnvio, Envio?>(
  ControladorEnvio.new,
);

/// Gerar: a IA faz as perguntas do documento lido. Sair do ecrã cancela:
/// se as perguntas chegam depois, o documento apaga-se. Não repete
/// sozinho («Tentar outra vez»), para não gastar a IA.
final geracaoProvider = FutureProvider.autoDispose<DocumentoEstudo>((
  ref,
) async {
  final envio = ref.read(envioProvider);
  final lido = envio?.leitura.value;
  final pedido = envio?.pedido;
  if (lido == null || pedido == null) {
    throw const SemEnvio();
  }
  var cancelado = false;
  ref.onDispose(() => cancelado = true);
  final repositorio = ref.read(repositorioEstudoProvider);
  final documento = await repositorio.criar(lido, pedido);
  if (cancelado) {
    await repositorio.apagar(documento.id);
  } else {
    // O documento novo aparece em Estudar.
    ref.invalidate(documentosProvider);
  }
  return documento;
}, retry: (_, _) => null);
