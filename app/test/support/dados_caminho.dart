/// Dados de exemplo do Caminho e do Progresso (etapa 4), para testes e
/// capturas.
library;

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/controlador_caminho.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/domain/numeros_perfil.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_riverpod/misc.dart';

import 'sessao.dart';

/// Um caminho com os níveis antes de [nivel] feitos e os [passados]
/// primeiros passos de [nivel].
ProgressoCaminho progressoAte(NivelTrilha nivel, int passados) =>
    ProgressoCaminho(
      passados: {
        for (final n in NivelTrilha.values)
          for (var p = 1; p <= RegrasCaminho.passosPorNivel; p++)
            if (n.index < nivel.index || (n == nivel && p <= passados))
              ProgressoCaminho.chave(n, p),
      },
    );

/// O Caminho de Matemática em [progresso].
List<Override> caminhoMat(ProgressoCaminho progresso) => [
  repositorioCaminhoProvider.overrideWithValue(
    RepositorioCaminhoMemoria({'mat': progresso}),
  ),
];

/// A última lição acabada é [fim] (Resultado, Subiu).
List<Override> comFim(FimLicao fim) => [
  fimLicaoProvider.overrideWith(() => _FimFixo(fim)),
];

class _FimFixo extends ControladorFimLicao {
  _FimFixo(this._fim);

  final FimLicao _fim;

  @override
  FimLicao? build() => _fim;
}

/// O Resultado do PNG: «4/5 certas», «+40 XP», «1:52».
const fimResultado = FimLicao(
  disciplina: 'mat',
  nomeDisciplina: 'Matemática',
  nivel: NivelTrilha.iniciante,
  resultado: ResultadoLicao(
    no: 1,
    certas: 4,
    total: 5,
    tempo: Duration(minutes: 1, seconds: 52),
  ),
  avancou: true,
  resumo: ResumoNivel(licoes: 2, xp: 80, certas: 8, respondidas: 10),
);

/// O Subiu do PNG: «5/5 lições», «200 XP», «80%»: passou o passo 5.
const fimExame = FimLicao(
  disciplina: 'mat',
  nomeDisciplina: 'Matemática',
  nivel: NivelTrilha.iniciante,
  resultado: ResultadoLicao(
    no: 4,
    certas: 8,
    total: 10,
    tempo: Duration(minutes: 2),
  ),
  avancou: true,
  acabouNivel: true,
  resumo: ResumoNivel(licoes: 5, xp: 200, certas: 24, respondidas: 30),
);

/// As respostas de 30 dias até [testNow] (domingo): a semana do PNG do
/// Prog7, com a mesma forma das barras (S T Q Q S S D), e 3 semanas antes.
List<DiaEstudo> registoExemplo() {
  // Do dia mais antigo (há 27 dias) até hoje.
  const respostas = [
    6, 8, 10, 7, 9, 4, 6, // S1
    10, 12, 9, 11, 10, 8, 8, // S2
    9, 10, 8, 10, 7, 6, 9, // S3
    10, 14, 8, 18, 12, 6, 16, // S4: a semana do Prog7
  ];
  final hoje = DateTime(agoraTeste.year, agoraTeste.month, agoraTeste.day);
  return [
    for (final (i, n) in respostas.indexed)
      DiaEstudo(
        dia: DateTime(hoje.year, hoje.month, hoje.day - (27 - i)),
        respostas: n,
        certas: (n * 0.72).round(),
      ),
  ];
}

/// O [registoExemplo] com as disciplinas do Boletim da referência
/// (`5-progresso/3-ao-descer`): Matemática 108 de 120, Física 42 de 60 e
/// Português 27 de 60, este mês. Ficam todas num dia: o Boletim só conta
/// as disciplinas.
List<DiaEstudo> registoBoletim() {
  final dias = registoExemplo();
  final ontem = dias[dias.length - 2];
  dias[dias.length - 2] = DiaEstudo(
    dia: ontem.dia,
    respostas: ontem.respostas,
    certas: ontem.certas,
    disciplinas: const {
      'por': Contagem(respostas: 60, certas: 27),
      'fis': Contagem(respostas: 60, certas: 42),
      'mat': Contagem(respostas: 120, certas: 108),
    },
  );
  return dias;
}

/// Os números do Perfil (e o XP da viagem do Progresso) com [xp].
List<Override> comXp(int xp) => [
  repositorioNumerosProvider.overrideWithValue(NumerosFixos(xp)),
];

/// Números fixos, sem ler o ficheiro.
class NumerosFixos implements RepositorioNumeros {
  const NumerosFixos(this.xp);

  final int xp;

  @override
  Future<NumerosPerfil> ler() async =>
      NumerosPerfil(diasSeguidos: 0, xp: xp, lugarLiga: 1, medalhas: const []);
}

/// O registo do Progresso.
List<Override> comRegisto(List<DiaEstudo> dias) => [
  repositorioRegistoProvider.overrideWithValue(RepositorioRegistoMemoria(dias)),
];

/// Os lembretes, com um serviço falso (sem Android) e a pergunta por fazer.
List<Override> lembretes(ServicoLembretesFalso servico) => [
  servicoLembretesProvider.overrideWithValue(servico),
  repositorioLembretesProvider.overrideWithValue(RepositorioLembretesMemoria()),
];
