// Capturas do Perfil e da conta do fluxo novo, para comparar com
// o PNG do design com o mesmo ID.
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/versao_termos.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
import 'package:dondza/features/jogar/domain/bloqueada.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/legal/texto_legal.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:flutter/widgets.dart' show Offset, Scrollable;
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

    // 1-perfil: com 10 passos e as notas do mês, como no desenho.
    testWidgets(
      'Perfil',
      (tester) => capturarFluxo(
        tester,
        Rotas.perfil,
        'Perfil',
        perfil: ayrton,
        extra: [
          ...comPerfil(registo: registoBoletim()),
          ...lembretes(ServicoLembretesFalso()),
          ...comPassos(10),
        ],
      ),
    );

    for (final (rota, nome) in [
      (Rotas.editarPerfil, 'EditarPerfil'),
      (Rotas.definicoes, 'Definicoes'),
      (Rotas.relatorio, 'Relatorio'),
      // 6-escolher-avatar e 1-privacidade-e-termos.
      (Rotas.avatar, 'Avatar'),
      (Rotas.privacidade, 'Privacidade'),
      // 2-politica-capa: a capa, o que mais importa e o índice; o mesmo
      // ecrã para os quatro textos e para os Créditos.
      (Rotas.politicaPrivacidade, 'Politica'),
      (Rotas.legal(TextoLegal.regras), 'JogarComOutros'),
      (Rotas.legal(TextoLegal.encarregados), 'Encarregado'),
      (Rotas.legal(TextoLegal.creditos), 'CreditosLicencas'),
      // 7-agradecimentos.
      (Rotas.agradecimentos, 'Agradecimentos'),
      // Sem desenho no fluxo: seguem os cartões e os grupos do Perfil.
      (Rotas.medalhas, 'Medalhas'),
      (Rotas.creditos, 'Creditos'),
      (Rotas.liga, 'Liga'),
    ]) {
      testWidgets(
        nome,
        (tester) =>
            capturarFluxo(tester, rota, nome, perfil: ayrton, extra: extra),
      );
    }

    // 7-apagar-conta: com passos, para a tabela ter as quatro linhas.
    testWidgets(
      'ApagarConta',
      (tester) => capturarFluxo(
        tester,
        Rotas.apagarConta,
        'ApagarConta',
        perfil: ayrton,
        extra: [...extra, ...comPassos(10)],
      ),
    );

    // 3-politica-a-ler e 3-politica-mais-abaixo: tocar num ponto do
    // índice desce até lá; o título passa para o topo, com a linha laranja.
    for (final (ponto, nome) in [
      ('O que guardamos', 'PoliticaALer'),
      ('Os teus direitos', 'PoliticaMaisAbaixo'),
    ]) {
      testWidgets(
        nome,
        (tester) => capturarFluxo(
          tester,
          Rotas.politicaPrivacidade,
          nome,
          perfil: ayrton,
          extra: extra,
          preparar: (tester) async {
            // Sobe o índice um pouco, para o ponto aparecer.
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -240),
            );
            await esperar(tester);
            await tester.tap(find.text(ponto).first);
            await esperar(tester);
          },
        ),
      );
    }

    // Sem desenho no fluxo: as linhas finas da Privacidade.
    testWidgets(
      'Bloqueadas',
      (tester) => capturarFluxo(
        tester,
        Rotas.bloqueadas,
        'Bloqueadas',
        perfil: ayrton,
        extra: [
          ...extra,
          repositorioAmigosProvider.overrideWithValue(
            RepositorioAmigosFalso(
              bloqueadas: [
                Bloqueada(
                  const Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE'),
                  desde: DateTime(2026, 11, 28),
                ),
                Bloqueada(
                  const Jogador(id: 'ce', nome: 'Célia', iniciais: 'CE'),
                  desde: DateTime(2026, 12, 17),
                ),
              ],
            ),
          ),
        ],
      ),
    );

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
          await tester.tap(find.text('10.ª classe'));
          await esperar(tester);
        },
      ),
    );

    // Sem desenho no fluxo (secção 8.2): os Termos mudaram desde que a
    // pessoa os aceitou, e o Início avisa uma vez.
    testWidgets(
      'InicioTermos',
      (tester) => capturarFluxo(
        tester,
        Rotas.inicio,
        'InicioTermos',
        perfil: ayrton.copyWith(termosVersao: VersaoTermos.actual - 1),
        extra: extra,
      ),
    );
  });
}
