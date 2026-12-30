/// Os passos das disciplinas lidos dos ficheiros da app, para os testes
/// do Percebe e do Experimenta (nada do que se compara fica escrito no
/// teste).
library;

import 'dart:convert';
import 'dart:io';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/domain/passo.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:flutter_riverpod/misc.dart';

import 'dados_caminho.dart';

/// Os passos de [idFluxo] (`matematica`).
ConteudoDisciplina passosDe(String idFluxo) => ConteudoDisciplina.fromJson(
  jsonDecode(File('assets/data/passos/$idFluxo.json').readAsStringSync())
      as Map<String, Object?>,
);

/// O passo do Iniciante de [idFluxo] com o quadro em imagem: o das
/// referências 3-explicacao e 4-pergunta.
Passo passoComImagem(String idFluxo) =>
    passosDe(idFluxo)
        .doNivel(NivelTrilha.iniciante)
        .firstWhere((p) => p.quadro != null);

/// O id curto da app (`mat`) de cada id do fluxo (`matematica`).
final idCurto = {
  for (final MapEntry(:key, :value) in Disciplina.idsFluxo.entries) value: key,
};

/// Um passo do Iniciante aberto: a rota de um ecrã dele e o caminho com os
/// passos de antes feitos.
class PassoAberto {
  PassoAberto(this.id, this.numero);

  /// O passo com o quadro em imagem da disciplina [idFluxo].
  PassoAberto.comImagem(String idFluxo)
    : this(idCurto[idFluxo]!, passoComImagem(idFluxo).numero);

  /// O id curto (`mat`).
  final String id;

  /// De 1 a 5.
  final int numero;

  int get no => numero - 1;

  String get percebe => Rotas.percebe(id, NivelTrilha.iniciante, no);
  String get experimenta => Rotas.experimenta(id, NivelTrilha.iniciante, no);
  String get marra => Rotas.licao(id, NivelTrilha.iniciante, no);

  /// O caminho de [id] com os passos antes deste feitos.
  List<Override> get caminho =>
      caminhoDe(id, progressoAte(NivelTrilha.iniciante, no));
}
