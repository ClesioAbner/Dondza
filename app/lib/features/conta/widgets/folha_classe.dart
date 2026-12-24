import 'package:material_ui/material_ui.dart';

import '../../../core/account/objectivo.dart';
import '../../../design/design.dart';

/// Abre a folha «Em que classe estás?» (o ecrã Classe) e devolve a classe
/// guardada, ou `null` se fechou sem guardar.
Future<String?> abrirFolhaClasse(
  BuildContext context, {
  required String atual,
}) {
  return abrirFolha<String>(
    context,
    titulo: 'Em que classe estás?',
    conteudo: (_) => _EscolhaClasse(atual: atual),
  );
}

class _EscolhaClasse extends StatefulWidget {
  const _EscolhaClasse({required this.atual});

  final String atual;

  @override
  State<_EscolhaClasse> createState() => _EstadoEscolhaClasse();
}

class _EstadoEscolhaClasse extends State<_EscolhaClasse> {
  late String _escolhida = widget.atual;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        for (final classe in Classes.todas)
          _Linha(
            classe: classe,
            escolhida: classe == _escolhida,
            onTap: () => setState(() => _escolhida = classe),
          ),
        const SizedBox(height: 16),
        Botao(
          'Guardar',
          relevo: true,
          onTap: () => Navigator.of(context).pop(_escolhida),
        ),
      ],
    );
  }
}

/// Uma classe da lista: a escolhida é maior, a negrito e com fundo
/// verde-claro.
class _Linha extends StatelessWidget {
  const _Linha({
    required this.classe,
    required this.escolhida,
    required this.onTap,
  });

  final String classe;
  final bool escolhida;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      escolhido: escolhida,
      rotulo: '$classe classe',
      child: Container(
        height: escolhida ? 48 : 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: escolhida ? CorExtra.verdeClaro : null,
          borderRadius: BorderRadius.circular(Raio.botaoCartao),
        ),
        child: Text(
          classe,
          style: escolhida
              ? Letra.destaque.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )
              : Letra.botao.copyWith(
                  fontWeight: FontWeight.w400,
                  color: Cor.textoSecundario,
                ),
        ),
      ),
    );
  }
}
