import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/perfil/domain/numeros_perfil.dart';
import 'package:dondza/features/perfil/domain/relatorio.dart';
import 'package:dondza/features/perfil/perfil_screen.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const catalogo = <String, InfoDisciplina>{
    'mat': (nome: 'Matemática', imagem: 'ic_matematica.png'),
    'por': (nome: 'Português', imagem: 'ic_portugues.png'),
    'his': (nome: 'História', imagem: 'ic_historia.svg'),
  };
  final hoje = DateTime(2026, 12, 20);

  group('registo por disciplina', () {
    test('cada resposta conta no total e na disciplina', () {
      var dia = DiaEstudo(dia: hoje, respostas: 0, certas: 0);
      dia = dia.mais(certa: true, disciplina: 'mat');
      dia = dia.mais(certa: false, disciplina: 'mat');
      dia = dia.mais(certa: true);
      expect(dia.respostas, 3);
      expect(dia.certas, 2);
      expect(dia.disciplinas['mat']!.respostas, 2);
      expect(dia.disciplinas['mat']!.certas, 1);
      expect(dia.disciplinas, hasLength(1));
    });

    test('o JSON guarda as disciplinas e lê os dias antigos sem elas', () {
      final dia = DiaEstudo(
        dia: hoje,
        respostas: 2,
        certas: 1,
        disciplinas: const {'por': Contagem(respostas: 2, certas: 1)},
      );
      final lido = DiaEstudo.fromJson(dia.toJson());
      expect(lido.disciplinas['por']!.certas, 1);

      final antigo = DiaEstudo.fromJson(const {
        'dia': '2026-12-19',
        'respostas': 4,
        'certas': 3,
      });
      expect(antigo.disciplinas, isEmpty);
      expect(antigo.toJson().containsKey('disciplinas'), isFalse);
    });

    test('cada fonte de perguntas diz a sua disciplina', () {
      expect(const FonteDisciplina('his').disciplina, 'his');
      expect(const FonteGeo(ModoGeo.bandeira).disciplina, 'geo');
      expect(
        const FonteLicao(
          disciplina: 'mat',
          nivel: NivelTrilha.iniciante,
          passo: 1,
        ).disciplina,
        'mat',
      );
    });
  });

  group('Relatório do dia', () {
    test('o do PNG: 110%, Matemática «Muito bem», Português a praticar', () {
      final relatorio = RelatorioDia.de(
        DiaEstudo(
          dia: hoje,
          respostas: 11,
          certas: 8,
          disciplinas: const {
            'por': Contagem(respostas: 3, certas: 1),
            'mat': Contagem(respostas: 8, certas: 7),
          },
        ),
        meta: 10,
        catalogo: catalogo,
      );
      expect(relatorio.textoPercentagem, '110%');
      expect(relatorio.linhas.map((l) => l.nome), ['Matemática', 'Português']);
      expect(relatorio.linhas.first.avaliacao, Avaliacao.muitoBem);
      expect(relatorio.linhas.first.textoPerguntas, '8 perguntas');
      expect(relatorio.linhas.last.avaliacao, Avaliacao.praticarMais);
      expect(
        relatorio.dica,
        'Amanhã, faz uma lição de Português antes das batalhas.',
      );
    });

    test('a dica fala da disciplina mais fraca', () {
      final relatorio = RelatorioDia.de(
        DiaEstudo(
          dia: hoje,
          respostas: 8,
          certas: 3,
          disciplinas: const {
            'por': Contagem(respostas: 4, certas: 2),
            'his': Contagem(respostas: 4, certas: 1),
          },
        ),
        meta: 10,
        catalogo: catalogo,
      );
      expect(relatorio.dica, contains('História'));
    });

    test('tudo bem: dica de continuar; sem respostas: 0% e um convite', () {
      final bom = RelatorioDia.de(
        DiaEstudo(
          dia: hoje,
          respostas: 1,
          certas: 1,
          disciplinas: const {'mat': Contagem(respostas: 1, certas: 1)},
        ),
        meta: 10,
        catalogo: catalogo,
      );
      expect(bom.textoPercentagem, '10%');
      expect(bom.linhas.single.textoPerguntas, '1 pergunta');
      expect(bom.dica, startsWith('Bom trabalho'));

      final vazio = RelatorioDia.de(null, meta: 10, catalogo: catalogo);
      expect(vazio.textoPercentagem, '0%');
      expect(vazio.linhas, isEmpty);
      expect(vazio.dica, startsWith('Ainda não respondeste'));
    });

    test('disciplinas fora do catálogo e respostas sem disciplina', () {
      final relatorio = RelatorioDia.de(
        DiaEstudo(
          dia: hoje,
          respostas: 5,
          certas: 5,
          disciplinas: const {'xyz': Contagem(respostas: 2, certas: 2)},
        ),
        meta: 10,
        catalogo: catalogo,
      );
      // As 5 contam na meta; a disciplina desconhecida não aparece.
      expect(relatorio.textoPercentagem, '50%');
      expect(relatorio.linhas, isEmpty);
    });
  });

  group('Perfil', () {
    test('os números do JSON e os textos', () {
      final numeros = NumerosPerfil.fromJson(const {
        'diasSeguidos': 1,
        'xp': 520,
        'lugarLiga': 12,
        'medalhas': [
          {
            'nome': 'Campeão',
            'imagem': 'ic_trofeu.png',
            'como': 'Fica em 1.º na turma',
            'ganha': true,
          },
          {
            'nome': '30 dias',
            'imagem': 'ic_diario.png',
            'como': 'Joga 30 dias seguidos',
            'ganha': false,
          },
        ],
      });
      expect(numeros.textoLugar, '12.º');
      expect(numeros.rotuloDias, 'dia seguido');
      expect(numeros.ganhas.single.nome, 'Campeão');
      expect(numeros.porGanhar.single.como, 'Joga 30 dias seguidos');
    });

    test('a escola abreviada no topo', () {
      expect(
        escolaCurta('Escola Secundária Josina Machel'),
        'E. S. Josina Machel',
      );
      expect(
        escolaCurta('Escola Primária de Chamanculo'),
        'E. P. de Chamanculo',
      );
      expect(escolaCurta('Colégio Kitabu'), 'Colégio Kitabu');
    });
  });
}
