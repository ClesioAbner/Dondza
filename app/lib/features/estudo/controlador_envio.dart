import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/leitor_documentos.dart';
import 'data/seletor_ficheiros.dart';
import 'domain/documento.dart';

/// Um documento escolhido em Enviar e lido no telemóvel.
class Envio {
  const Envio({required this.ficheiro, required this.leitura});

  final FicheiroEscolhido ficheiro;

  /// A ler; o texto lido; ou [FicheiroInvalido] / [PdfSemTexto].
  final AsyncValue<DocumentoLido> leitura;
}

/// Enviar → Nova sessão. Guarda o documento escolhido até se pedirem as
/// perguntas (depois, é o ControladorCriacao que o tem).
class ControladorEnvio extends Notifier<Envio?> {
  @override
  Envio? build() => null;

  /// Abre o seletor do Android e começa a ler o ficheiro escolhido.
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

  /// Fim do envio (perguntas pedidas ou erro).
  void limpar() => state = null;
}

final envioProvider = NotifierProvider<ControladorEnvio, Envio?>(
  ControladorEnvio.new,
);
