import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'textos_legais.dart';

/// Termos e Política de privacidade: o texto de [documento], por partes.
/// Abre-se com ou sem sessão (a folha de entrar mostra-os antes da conta).
class EcraDocumentoLegal extends StatelessWidget {
  const EcraDocumentoLegal(this.documento, {super.key});

  final DocumentoLegal documento;

  @override
  Widget build(BuildContext context) {
    return EcraPasso(
      titulo: documento.titulo,
      // Sem sessão a Capa; com ela, o router leva ao Início.
      onVoltar: () => context.voltarOuIr(Rotas.capa),
      filhos: [
        const SizedBox(height: 4),
        Text(
          DocumentoLegal.actualizado,
          style: Letra.pequena.copyWith(
            fontWeight: FontWeight.w400,
            color: Cor.textoSecundario,
          ),
        ),
        for (final seccao in documento.seccoes) _Seccao(seccao),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Seccao extends StatelessWidget {
  const _Seccao(this.seccao);

  final SeccaoLegal seccao;

  @override
  Widget build(BuildContext context) {
    final texto = Letra.corpo.copyWith(fontSize: 15, height: 1.55);
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(seccao.titulo, style: Letra.botao),
          ),
          for (final paragrafo in seccao.paragrafos) ...[
            const SizedBox(height: 8),
            Text(paragrafo, style: texto),
          ],
        ],
      ),
    );
  }
}
