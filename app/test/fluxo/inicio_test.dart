import 'package:dondza/app/rotas.dart';
import 'package:dondza/design/componentes/barra_navegacao.dart';
import 'package:dondza/features/inicio/domain/resumo_inicio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/sessao.dart';

/// A Home (Início) do fluxo novo.
void main() {
  group('ResumoInicio', () {
    ResumoInicio resumo({int faltam = 7, int dias = 7}) => ResumoInicio(
      foto: 's_aluno',
      perguntasEmFalta: faltam,
      diasSeguidos: dias,
      continuar: const LicaoEmCurso(
        disciplina: 'Matemática',
        nivel: 'Iniciante',
        licao: 3,
        totalLicoes: 5,
        progresso: 0.45,
      ),
      disciplinas: const [],
    );

    test('a meta e a sequência no plural e no singular', () {
      expect(resumo().textoMeta, 'Faltam 7 perguntas hoje');
      expect(resumo(faltam: 1).textoMeta, 'Falta 1 pergunta hoje');
      expect(resumo().textoSequencia, '7 dias seguidos');
      expect(resumo(dias: 1).textoSequencia, '1 dia seguido');
    });

    test('o cartão «Continua»', () {
      final licao = resumo().continuar;
      expect(licao.rotulo, 'CONTINUA · INICIANTE');
      expect(licao.textoLicao, 'Lição 3 de 5');
    });
  });

  group('ecrã', () {
    Future<void> abrir(WidgetTester tester) async {
      await pumpDondza(tester, Rotas.inicio, overrides: sessao());
      await esperar(tester);
    }

    testWidgets('mostra os textos do PNG', (tester) async {
      await abrir(tester);
      for (final texto in [
        'Olá!',
        'Faltam 7 perguntas hoje',
        'CONTINUA · INICIANTE',
        'Matemática',
        'Lição 3 de 5',
        'Continuar',
        'Disciplinas',
        'Desafia a tua turma',
        'Criar sala',
        'Duelo de bandeiras',
        '4 amigos, 8 rondas',
      ]) {
        expect(find.text(texto), findsWidgets, reason: texto);
      }
    });

    testWidgets('os botões de imagem têm texto para o leitor de ecrã', (
      tester,
    ) async {
      await abrir(tester);
      expect(find.bySemanticsLabel('O teu perfil'), findsOneWidget);
      expect(find.bySemanticsLabel('7 dias seguidos'), findsOneWidget);
      expect(find.bySemanticsLabel('Ver todas'), findsOneWidget);
    });

    testWidgets('a barra tem as 5 abas e o Início escolhido', (tester) async {
      await abrir(tester);
      for (final aba in Aba.values) {
        expect(find.text(aba.rotulo), findsOneWidget, reason: aba.rotulo);
      }
      final barra = tester.widget<BarraNavegacao>(find.byType(BarraNavegacao));
      expect(barra.atual, Aba.inicio);
    });

    testWidgets('Continuar abre a trilha', (tester) async {
      await abrir(tester);
      await tester.tap(find.text('Continuar'));
      await esperar(tester);
      expect(find.text('Olá!'), findsNothing);
    });
  });
}
