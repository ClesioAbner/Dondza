import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'domain/estudo.dart';

/// «Quem lê o teu documento» (`0-antes-de-enviar`): aparece uma só vez,
/// antes do primeiro envio. Sem «Concordo», nada sai do telemóvel. Devolve
/// `true` com «Concordo, continuar».
class EcraAntesDeEnviar extends StatelessWidget {
  const EcraAntesDeEnviar({super.key});

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.2,
    color: Cor.texto,
  );

  static const _texto = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 19,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: Cor.texto,
  );

  @override
  Widget build(BuildContext context) {
    void sair([bool aceitou = false]) => context.pop(aceitou);
    return EcraPasso(
      onVoltar: sair,
      filhos: [
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: const Text('Quem lê o teu documento', style: _titulo),
        ),
        const SizedBox(height: 16),
        const Text(
          'As perguntas são feitas por uma inteligência artificial da '
          '${RegrasEstudo.servicoIa}.',
          style: _texto,
        ),
        const SizedBox(height: 14),
        const Text(
          'Mandamos só o ficheiro que escolheres. O teu nome e o teu número '
          'nunca vão.',
          style: _texto,
        ),
        const SizedBox(height: 14),
        const Text(
          'Quando apagares o documento, apagamos também o ficheiro no '
          'servidor.',
          style: _texto,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Botao.texto(
            'Ler a política de privacidade',
            onTap: () => context.push(Rotas.politicaPrivacidade),
          ),
        ),
      ],
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao('Concordo, continuar', onTap: () => sair(true)),
          const SizedBox(height: 8),
          Botao.texto('Agora não', onTap: sair),
        ],
      ),
    );
  }
}
