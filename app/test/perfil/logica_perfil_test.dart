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
    String? assunto(ChavePasso passo) =>
        passo.disciplina == 'por' ? 'Há ou à?' : null;

    RelatorioDia relatorio(DiaEstudo? dia) => RelatorioDia.de(
      dia,
      hoje: hoje,
      meta: 10,
      catalogo: catalogo,
      assuntoDe: assunto,
    );

    test('o do PNG: meta feita, Matemática primeiro, amanhã Português', () {
      final dia = relatorio(
        DiaEstudo(
          dia: hoje,
          respostas: 11,
          certas: 8,
          segundos: 7 * 60,
          disciplinas: const {
            'por': Contagem(respostas: 3, certas: 1),
            'mat': Contagem(respostas: 8, certas: 7),
          },
          passos: const {
            'por/basico/2': Contagem(respostas: 3, certas: 1),
            'mat/basico/0': Contagem(respostas: 8, certas: 7),
          },
        ),
      );
      expect(dia.titulo, 'Meta feita');
      expect(dia.resumo, '11 de 10, em 7 minutos');
      expect(dia.diaSemana, 'domingo');
      expect(dia.linhas.map((l) => l.nome), ['Matemática', 'Português']);
      expect(dia.linhas.first.texto, '7 certas em 8');
      expect(dia.linhas.last.texto, '1 certa em 3');
      expect(dia.disciplinaAmanha, 'por');
      expect(
        dia.conselho,
        'Começa por «Há ou à?». Falhaste duas perguntas neste passo.',
      );
    });

    test('falta para a meta; sem falhas, segue em frente', () {
      final dia = relatorio(
        DiaEstudo(
          dia: hoje,
          respostas: 9,
          certas: 9,
          disciplinas: const {'mat': Contagem(respostas: 9, certas: 9)},
        ),
      );
      expect(dia.titulo, 'Falta 1 para a meta');
      expect(dia.resumo, '9 de 10');
      expect(dia.amanha, isNull);
      expect(dia.conselho, startsWith('Hoje acertaste tudo'));
    });

    test('sem respostas: ainda não marraste, sem conselho', () {
      final vazio = relatorio(null);
      expect(vazio.titulo, 'Hoje ainda não marraste.');
      expect(vazio.linhas, isEmpty);
      expect(vazio.conselho, isNull);
    });

    test('disciplinas fora do catálogo ficam de fora', () {
      final dia = relatorio(
        DiaEstudo(
          dia: hoje,
          respostas: 5,
          certas: 5,
          disciplinas: const {'xyz': Contagem(respostas: 2, certas: 2)},
        ),
      );
      // As 5 contam na meta; a disciplina desconhecida não aparece.
      expect(dia.titulo, 'Faltam 5 para a meta');
      expect(dia.linhas, isEmpty);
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
