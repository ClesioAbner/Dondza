/// Dados de exemplo do Perfil e da conta (fluxo 6), para testes e
/// capturas: o Ayrton dos PNG e o Relatório do dia.
library;

import 'dart:async';

import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/lembretes.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/data/seletor_fotografia.dart';
import 'package:dondza/features/perfil/domain/numeros_perfil.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_riverpod/misc.dart';

import 'dados_caminho.dart';
import 'sessao.dart';

/// O aluno dos PNG do Perfil.
const ayrton = Perfil(
  nome: 'Ayrton Macamo',
  classe: '10.ª classe',
  cidade: 'Maputo',
  provincia: 'Maputo',
  escola: 'Escola Secundária Josina Machel',
  foto: 's_aluno',
  email: 'ayrton.macamo@gmail.com',
  lembretes: Lembretes(hora: 18),
  entrada: FormaEntrada.google,
);

/// O dia do Relatório: 8 de Matemática (7 certas) e 3 de Português
/// (1 certa), com a meta de 10: «110%».
List<DiaEstudo> diaRelatorio() => [
  DiaEstudo(
    dia: DateTime(agoraTeste.year, agoraTeste.month, agoraTeste.day),
    respostas: 11,
    certas: 8,
    disciplinas: const {
      'mat': Contagem(respostas: 8, certas: 7),
      'por': Contagem(respostas: 3, certas: 1),
    },
  ),
];

/// Números que nunca chegam (SkPerfil).
class NumerosParados implements RepositorioNumeros {
  @override
  Future<NumerosPerfil> ler() => Completer<NumerosPerfil>().future;
}

/// Números que falham (o erro do Perfil).
class NumerosFalham implements RepositorioNumeros {
  var pedidos = 0;

  @override
  Future<NumerosPerfil> ler() async {
    pedidos++;
    throw Exception('sem rede');
  }
}

/// Uma conta nova com o nome mais comprido que se aceita, sem classe,
/// escola, cidade nem fotografia.
const contaNova = Perfil(
  nome: 'Ana Maria da Conceição Macuácua Nhantumbo',
  email: 'ana.nova@gmail.com',
  entrada: FormaEntrada.email,
);

/// Os números de uma conta nova: tudo a zero e nenhuma medalha ganha.
class NumerosContaNova implements RepositorioNumeros {
  @override
  Future<NumerosPerfil> ler() async => NumerosPerfil(
    diasSeguidos: 0,
    xp: 0,
    lugarLiga: 30,
    medalhas: [
      for (final (nome, imagem) in [
        ('Campeão', 'ic_trofeu.png'),
        ('7 dias', 'ic_diario.png'),
        ('Duelista', 'ic_batalha.png'),
        ('Contas', 'ic_matematica.png'),
        ('Sala cheia', 'ic_sala.png'),
      ])
        Medalha(nome: nome, imagem: imagem, como: 'Joga', ganha: false),
    ],
  );
}

/// O Perfil com o [registo] do dia, a [fotografia] que o seletor devolve
/// e os [numeros] dados.
List<Override> comPerfil({
  List<DiaEstudo> registo = const [],
  SeletorFotografia? fotografia,
  RepositorioNumeros? numeros,
}) => [
  ...comRegisto(registo),
  seletorFotografiaProvider.overrideWithValue(
    fotografia ?? SeletorFotografiaFalso(),
  ),
  ?switch (numeros) {
    final numeros? => repositorioNumerosProvider.overrideWithValue(numeros),
    null => null,
  },
];
