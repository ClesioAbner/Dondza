// Capturas do Perfil e da conta do fluxo novo, para comparar com
// `dondza-fluxo/dondza-fluxo/ecras/png/<ID>.png`.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_caminho.dart';
import '../support/dados_perfil.dart';

void main() {
  setUpAll(loadAppFonts);

  group('perfil e conta', () {
    final extra = [
      ...comPerfil(registo: diaRelatorio()),
      ...lembretes(ServicoLembretesFalso()),
    ];

    // Conta nova (sem desenho no fluxo): nome comprido, sem escola nem
    // fotografia, as medalhas a cinzento.
    testWidgets(
      'PerfilNovo',
      (tester) => capturarFluxo(
        tester,
        Rotas.perfil,
        'PerfilNovo',
        perfil: contaNova,
        extra: [
          ...comPerfil(numeros: NumerosContaNova()),
          ...lembretes(ServicoLembretesFalso()),
        ],
      ),
    );

    for (final (rota, nome) in [
      (Rotas.perfil, 'Perfil'),
      (Rotas.editarPerfil, 'EditarPerfil'),
      (Rotas.definicoes, 'Definicoes'),
      (Rotas.relatorio, 'Relatorio'),
      (Rotas.apagarConta, 'ApagarConta'),
      // Sem desenho no fluxo: seguem os cartões e os grupos do Perfil.
      (Rotas.medalhas, 'Medalhas'),
      (Rotas.privacidade, 'Privacidade'),
      (Rotas.creditos, 'Creditos'),
      (Rotas.liga, 'Liga'),
    ]) {
      testWidgets(
        nome,
        (tester) =>
            capturarFluxo(tester, rota, nome, perfil: ayrton, extra: extra),
      );
    }

    testWidgets(
      'Liga_Escola',
      (tester) => capturarFluxo(
        tester,
        Rotas.liga,
        'Liga_Escola',
        perfil: ayrton,
        extra: extra,
        preparar: (tester) async {
          await tester.tap(find.text('Escola'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'SkPerfil',
      (tester) => capturarFluxo(
        tester,
        Rotas.perfil,
        'SkPerfil',
        perfil: ayrton,
        extra: [
          ...comPerfil(registo: diaRelatorio(), numeros: NumerosParados()),
          ...lembretes(ServicoLembretesFalso()),
        ],
      ),
    );

    testWidgets(
      'ClasseEditar',
      (tester) => capturarFluxo(
        tester,
        Rotas.editarPerfil,
        'ClasseEditar',
        perfil: ayrton,
        extra: extra,
        preparar: (tester) async {
          await tester.tap(find.text('Classe'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'ContaApagada',
      (tester) => capturarFluxo(
        tester,
        Rotas.contaApagada,
        'ContaApagada',
        perfil: null,
        extra: extra,
      ),
    );
  });
}
