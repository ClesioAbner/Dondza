import 'package:material_ui/material_ui.dart';

import '../../../core/imagens.dart';
import '../../../design/design.dart';

/// «Joga com a tua turma» (`6-jogar`): a foto de ponta a ponta, «Criar
/// sala» e as 6 casas do código para entrar na sala de alguém.
class SalaComCodigo extends StatelessWidget {
  const SalaComCodigo({
    super.key,
    required this.codigo,
    required this.onCriar,
    required this.onCodigo,
    this.erro,
  });

  final TextEditingController codigo;
  final VoidCallback onCriar;

  /// Os 6 dígitos estão escritos.
  final ValueChanged<String> onCodigo;

  /// «Não há nenhuma sala com este código.», por baixo das casas.
  final String? erro;

  /// `object-position: 75% 60%`, como no Início.
  static const _enquadramento = Alignment(0.5, 0.2);

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 27,
    fontWeight: FontWeight.w800,
    height: 1.12,
    letterSpacing: -1,
    color: CorExtra.branco,
  );

  static const _texto = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: Letra.alturaNormal,
    color: CorExtra.branco,
  );

  @override
  Widget build(BuildContext context) {
    final erro = this.erro;
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            Imagens.file('foto_patio.jpg'),
            fit: BoxFit.cover,
            alignment: _enquadramento,
            cacheWidth: 1080,
            excludeFromSemantics: true,
          ),
        ),
        // Véu escuro, mais forte à esquerda, para o texto e as casas.
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  CorExtra.veuFoto[0],
                  CorExtra.veuFoto[1],
                  CorExtra.veuFoto[1],
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.abas, 16, Margem.abas, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: const Text('Joga com\na tua turma', style: _titulo),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Tocavel(
                  onTap: onCriar,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: Altura.toque),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: 1,
                      child: Text(
                        'Criar sala',
                        style: _texto.copyWith(
                          fontSize: 19,
                          decoration: TextDecoration.underline,
                          decorationColor: CorExtra.branco,
                          decorationThickness: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              const ExcludeSemantics(
                child: Text('Ou escreve o código', style: _texto),
              ),
              const SizedBox(height: 8),
              CampoCodigo(
                controller: codigo,
                autofocus: false,
                sobreFoto: true,
                rotulo: 'Ou escreve o código da sala, 6 dígitos',
                onCompleto: onCodigo,
              ),
              if (erro != null) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    erro,
                    style: _texto.copyWith(
                      fontSize: 15,
                      color: CorExtra.laranjaFundo,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
