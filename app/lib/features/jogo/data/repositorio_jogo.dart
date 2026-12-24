import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/pergunta_jogo.dart';

/// Fonte das perguntas do jogo. Por agora sem servidor; o motor de quiz com
/// o banco de perguntas chega na etapa 3.
abstract interface class RepositorioJogo {
  Future<PerguntaEmJogo> perguntaAtual();
}

/// Lê a pergunta do PNG da Pergunta de `assets/data/jogo_demo.json`.
class RepositorioJogoFalso implements RepositorioJogo {
  const RepositorioJogoFalso();

  @override
  Future<PerguntaEmJogo> perguntaAtual() async {
    final json = await rootBundle.loadString('assets/data/jogo_demo.json');
    return PerguntaEmJogo.fromJson(jsonDecode(json) as Map<String, Object?>);
  }
}

final repositorioJogoProvider = Provider<RepositorioJogo>(
  (_) => const RepositorioJogoFalso(),
);

/// A pergunta que está no ecrã.
final perguntaAtualProvider = FutureProvider.autoDispose<PerguntaEmJogo>(
  (ref) => ref.watch(repositorioJogoProvider).perguntaAtual(),
);
