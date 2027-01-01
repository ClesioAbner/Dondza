import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/abrir_app.dart';
import 'support/sessao.dart';

/// Os ecrãs novos da actualização abrem sem erros de desenho.
void main() {
  final rotas = [
    Rotas.lembretes,
    Rotas.relatorio,
    Rotas.definicoes,
    Rotas.metaDiaria,
    Rotas.conta,
    Rotas.osTeusDados,
    Rotas.bloqueadas,
    Rotas.apagarConta,
    Rotas.ajuda,
    Rotas.naoExiste,
    Rotas.manutencao,
    Rotas.erroNosso,
    Rotas.versaoNova,
    Rotas.semInternet,
    Rotas.estudoAntesDeEnviar,
    Rotas.estudoErro(ProblemaFicheiro.fotografias, nome: 'Fotos.pdf'),
    Rotas.estudoErro(ProblemaFicheiro.palavraPasse),
    Rotas.entrarTurmaCaminho,
    Rotas.entrarTurma('48291570'),
    Rotas.ligaTurma,
  ];
  for (final rota in rotas) {
    testWidgets('abre $rota', (tester) async {
      await pumpDondza(tester, rota, overrides: sessao());
      await esperar(tester);
      await esperar(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
