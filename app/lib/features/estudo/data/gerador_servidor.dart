import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../domain/documento.dart';
import '../domain/estudo.dart';
import 'gerador_perguntas.dart';

/// Manda um pedido JSON e devolve a resposta JSON.
typedef EnviarJson = Future<Map<String, Object?>> Function(
  Uri endereco,
  Map<String, Object?>,
);

/// A IA dos documentos (Groq), através do servidor da DONDZA. A chave do
/// Groq fica só no servidor (`servidor/ia-groq/`): nunca vai na app.
///
/// O servidor tem dois pedidos:
/// - `POST /perguntas` `{nome, texto, tipo, quantidade}` →
///   `{disciplina, perguntas: [{enunciado, opcoes, certa, resposta, pagina,
///   excerto, destaques, explicacao, ideias, figura, dificuldade}]}`
/// - `POST /corrigir` `{pergunta, modelo, resposta}` → `{certa}`
/// - `POST /ideias` `{pergunta, ideias, resposta}` → `{ditas: [bool]}`
///
/// Quando houver contas no servidor, é ele que deve guardar as respostas
/// certas e corrigir (regras do fluxo); por agora guarda-as o repositório.
class GeradorServidor implements GeradorPerguntas {
  GeradorServidor(this.endereco, {EnviarJson? enviar})
    : _enviar = enviar ?? enviarJson;

  final Uri endereco;
  final EnviarJson _enviar;

  @override
  Future<PerguntasGeradas> gerar(
    DocumentoLido documento,
    PedidoPerguntas pedido,
  ) async {
    final resposta = await _enviar(endereco.resolve('perguntas'), {
      'nome': documento.nome,
      'texto': documento.textoParaIa(),
      'tipo': pedido.tipo.name,
      'quantidade': pedido.quantidade,
    });
    final perguntas = resposta['perguntas'];
    final disciplina = resposta['disciplina'];
    return PerguntasGeradas(
      disciplina: disciplina is String && disciplina.trim().isNotEmpty
          ? disciplina.trim()
          : null,
      perguntas: [
        if (perguntas is List)
          for (final p in perguntas.whereType<Map<String, Object?>>())
            ?PerguntaGerada.deJson(p),
      ].take(pedido.quantidade).toList(),
    );
  }

  @override
  Future<bool> corrigirAberta({
    required String pergunta,
    required String modelo,
    required String resposta,
  }) async {
    final correcao = await _enviar(endereco.resolve('corrigir'), {
      'pergunta': pergunta,
      'modelo': modelo,
      'resposta': resposta,
    });
    return correcao['certa'] == true;
  }

  @override
  Future<List<bool>> ideiasDitas({
    required String pergunta,
    required List<String> ideias,
    required String resposta,
  }) async {
    final correcao = await _enviar(endereco.resolve('ideias'), {
      'pergunta': pergunta,
      'ideias': ideias,
      'resposta': resposta,
    });
    final ditas = correcao['ditas'];
    return [
      for (var i = 0; i < ideias.length; i++)
        ditas is List && i < ditas.length && ditas[i] == true,
    ];
  }
}

/// Um pedido HTTP com o `HttpClient` do Dart. A IA pode levar um minuto
/// («Pode demorar um minuto»).
Future<Map<String, Object?>> enviarJson(
  Uri endereco,
  Map<String, Object?> corpo,
) async {
  final cliente = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final pedido = await cliente.postUrl(endereco);
    pedido.headers.contentType = ContentType.json;
    pedido.add(utf8.encode(jsonEncode(corpo)));
    final resposta = await pedido.close().timeout(const Duration(seconds: 90));
    final texto = await resposta
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 90));
    if (resposta.statusCode != HttpStatus.ok) {
      throw HttpException('O servidor respondeu ${resposta.statusCode}.');
    }
    final json = jsonDecode(texto);
    if (json is! Map<String, Object?>) {
      throw const FormatException('Resposta do servidor inválida.');
    }
    return json;
  } finally {
    cliente.close(force: true);
  }
}
