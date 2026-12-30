/// Dados de exemplo do Caminho e do Progresso (etapa 4), para testes e
/// capturas.
library;

import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/caminho/controlador_caminho.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/disciplinas/domain/ronda.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/domain/numeros_perfil.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:dondza/features/progresso/passos_feitos.dart';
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
List<Override> caminhoMat(ProgressoCaminho progresso) =>
    caminhoDe('mat', progresso);

/// O Caminho da disciplina [id] em [progresso].
List<Override> caminhoDe(String id, ProgressoCaminho progresso) => [
  repositorioCaminhoProvider.overrideWithValue(
    RepositorioCaminhoMemoria({id: progresso}),
  ),
];

/// A última Marra acabada é [fim] (o resultado).
List<Override> comFim(FimLicao fim) => [
  fimLicaoProvider.overrideWith(() => _FimFixo(fim)),
];

class _FimFixo extends ControladorFimLicao {
  _FimFixo(this._fim);

  final FimLicao _fim;

  @override
  FimLicao? build() => _fim;
}

/// O fim de uma Marra para os resultados de `13-quiz-e-passos`: [certas]
/// em 10 no passo [no] (0–4). As que falhou são as primeiras perguntas da
/// Marra do PNG ([RepositorioQuizPng]), respondidas com «24».
FimLicao fimMarra(
  TipoFim tipo, {
  int no = 2,
  int certas = 8,
  NivelTrilha nivel = NivelTrilha.iniciante,
  String disciplina = 'mat',
  String nome = 'Matemática',
  ContaRepeticao repeticao = (falhadas: 0, novas: 0, certas: 0),
}) {
  final falhadas = 10 - certas;
  return FimLicao(
    disciplina: disciplina,
    nomeDisciplina: nome,
    nivel: nivel,
    resultado: ResultadoLicao(
      no: no,
      certas: certas,
      total: 10,
      tempo: const Duration(minutes: 2),
    ),
    avancou: tipo.passou,
    resumo: const ResumoNivel(),
    tipo: tipo,
    repeticao: repeticao,
    erradas: [
      for (var i = 1; i <= falhadas; i++)
        RespostaDada(
          pergunta: PerguntaQuiz(
            id: 'marra-png-$i',
            enunciado: i == 1 ? 'Quanto é 12²?' : 'Quanto é 12²? ($i)',
            opcoes: const ['24', '124', '122', '144'],
            nivel: nivel,
          ),
          correcao: const Correcao(
            escolhida: 0,
            indiceCerto: 3,
            explicacao: '12 × 12 = 144.',
          ),
        ),
    ],
  );
}

/// Os 7 resultados das referências, com o caminho que cada uma mostra.
final finsReferencia = <String, (FimLicao, ProgressoCaminho)>{
  '5-passaste': (
    fimMarra(TipoFim.passaste),
    progressoAte(NivelTrilha.iniciante, 3),
  ),
  '5-passaste-tudo-certo': (
    fimMarra(TipoFim.tudoCerto, certas: 10),
    progressoAte(NivelTrilha.iniciante, 3),
  ),
  '6-ainda-nao': (
    fimMarra(
      TipoFim.aindaNao,
      certas: 5,
      repeticao: (falhadas: 5, novas: 5, certas: 0),
    ),
    progressoAte(NivelTrilha.iniciante, 2),
  ),
  '7-passaste-de-nivel': (
    fimMarra(TipoFim.passasteNivel, no: 4, certas: 9),
    progressoAte(NivelTrilha.medio, 0),
  ),
  '8-acabaste-a-disciplina': (
    fimMarra(
      TipoFim.acabasteDisciplina,
      no: 4,
      certas: 9,
      nivel: NivelTrilha.dificil,
    ),
    progressoAte(NivelTrilha.dificil, 5),
  ),
  '9-acabaste-o-nivel-mas-nao-ha-mais': (
    fimMarra(TipoFim.acabasteNivelSemMais, no: 4, certas: 9),
    progressoAte(NivelTrilha.medio, 0),
  ),
  '9-passaste-mas-nao-ha-mais': (
    fimMarra(
      TipoFim.passasteSemMais,
      no: 0,
      disciplina: 'bio',
      nome: 'Biologia',
    ),
    progressoAte(NivelTrilha.iniciante, 1),
  ),
};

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

/// A viagem do Progresso (e os «passos feitos» do Perfil) com [passos].
List<Override> comPassos(int passos) => [
  passosFeitosProvider.overrideWithValue(passos),
];

/// Os números do Perfil com [xp].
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
