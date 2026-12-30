import 'package:material_ui/material_ui.dart';

import '../../../core/conta/classes.dart';
import '../../../design/design.dart';

/// Abre a folha «Em que classe estás?» e devolve o que escolheu: uma das
/// [Classes.todas] ou [Classes.naoDizer]; `null` se fechou sem guardar.
Future<String?> abrirFolhaClasse(
  BuildContext context, {
  required String? atual,
}) {
  return abrirFolha<String>(
    context,
    titulo: 'Em que classe estás?',
    conteudo: (_) => _EscolhaClasse(atual: atual),
  );
}

class _EscolhaClasse extends StatefulWidget {
  const _EscolhaClasse({required this.atual});

  final String? atual;

  @override
  State<_EscolhaClasse> createState() => _EstadoEscolhaClasse();
}

class _EstadoEscolhaClasse extends State<_EscolhaClasse> {
  late String _escolhida = widget.atual ?? Classes.naoDizer;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        for (final classe in [...Classes.todas, Classes.naoDizer])
          _Linha(
            classe: classe,
            escolhida: classe == _escolhida,
            onTap: () => setState(() => _escolhida = classe),
          ),
        const SizedBox(height: 16),
        Botao('Guardar', onTap: () => Navigator.of(context).pop(_escolhida)),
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
      rotulo: classe,
      child: Container(
        height: escolhida ? 48 : 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: escolhida ? context.cores.realce : null,
          borderRadius: BorderRadius.circular(Raio.botaoCartao),
        ),
        child: Text(
          classe,
          style: escolhida
              ? context.letra.destaque.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )
              : context.letra.botao.copyWith(
                  fontWeight: FontWeight.w400,
                  color: context.cores.textoSecundario,
                ),
        ),
      ),
    );
  }
}
