// Capturas dos ecrãs novos das actualizações (parte 2), para comparar com
// o JPG do design com o mesmo nome (`ecras/`).
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/turmas/data/repositorio_turmas.dart';
import 'package:flutter/widgets.dart' show EditableText, FocusManager;
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_caminho.dart';
import '../support/dados_perfil.dart';

void main() {
  setUpAll(loadAppFonts);

  final perfil = [
    ...comPerfil(registo: diaRelatorio()),
    ...lembretes(ServicoLembretesFalso()),
  ];

  // Ecrãs que abrem sozinhos, sem tocar em nada.
  const simples = {
    'Lembretes': Rotas.lembretes,
    'MetaDiaria': Rotas.metaDiaria,
    'OsTeusDados': Rotas.osTeusDados,
    'Ajuda': Rotas.ajuda,
    'NaoExiste': Rotas.naoExiste,
    'Manutencao': Rotas.manutencao,
    'ErroNosso': Rotas.erroNosso,
    'VersaoNova': Rotas.versaoNova,
    'SemInternet': Rotas.semInternet,
  };
  for (final MapEntry(key: nome, value: rota) in simples.entries) {
    testWidgets(
      nome,
      (tester) => capturarFluxo(tester, rota, nome, extra: perfil),
    );
  }

  // 4-entrar-confirmar: o código inteiro e «É esta?».
  testWidgets(
    'EntrarTurma',
    (tester) => capturarFluxo(
      tester,
      Rotas.entrarTurmaCaminho,
      'EntrarTurma',
      extra: [
        repositorioTurmasProvider.overrideWithValue(RepositorioTurmasFalso()),
      ],
      preparar: (tester) async {
        await tester.enterText(find.byType(EditableText), '48291570');
        await esperar(tester);
        FocusManager.instance.primaryFocus?.unfocus();
        await esperar(tester);
      },
    ),
  );
}
