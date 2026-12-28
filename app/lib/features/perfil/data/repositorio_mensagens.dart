import 'package:flutter_riverpod/flutter_riverpod.dart';

/// O que o aluno escreve na Ajuda das Definições.
enum TipoMensagem {
  /// «Reportar um problema».
  problema,

  /// «Dar uma sugestão».
  sugestao,
}

/// Para onde vão os problemas e as sugestões. Com servidor, guarda-os lá
/// para a equipa ler.
abstract interface class RepositorioMensagens {
  Future<void> enviar(TipoMensagem tipo, String texto);
}

/// Sem servidor: guarda as mensagens em memória, com uma pequena espera
/// para se ver o botão a enviar.
class RepositorioMensagensFalso implements RepositorioMensagens {
  RepositorioMensagensFalso({this.espera = const Duration(milliseconds: 400)});

  final Duration espera;
  final enviadas = <({TipoMensagem tipo, String texto})>[];

  @override
  Future<void> enviar(TipoMensagem tipo, String texto) async {
    await Future<void>.delayed(espera);
    enviadas.add((tipo: tipo, texto: texto));
  }
}

final repositorioMensagensProvider = Provider<RepositorioMensagens>(
  (_) => RepositorioMensagensFalso(),
);
