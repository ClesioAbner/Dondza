import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'topo.dart';

/// Abre uma folha de baixo do design novo (Classe): cantos de 28 em cima,
/// a pega cinzenta, o título de 20 e o × para fechar, sobre um véu escuro.
Future<T?> abrirFolha<T>(
  BuildContext context, {
  String? titulo,
  bool pega = true,
  required Widget Function(BuildContext) conteudo,
}) {
  return abrirFolhaCom<T>(
    context,
    (context) => Folha(titulo: titulo, pega: pega, child: conteudo(context)),
  );
}

/// Como [abrirFolha], mas quem chama desenha a [Folha]: serve quando o
/// título muda com a folha aberta (Cria a tua conta ↔ Entra na tua conta).
///
/// [veu] escurece o que fica por trás; a folha da conta usa um mais leve,
/// para a fotografia da Capa se ver.
Future<T?> abrirFolhaCom<T>(
  BuildContext context,
  Widget Function(BuildContext) folha, {
  Color veu = CorExtra.veuFolha,
}) {
  return showModalBottomSheet<T>(
    context: context,
    // Por cima de tudo, também da barra das abas (Consentimento, Enviar).
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: context.cores.fundo,
    barrierColor: veu,
    barrierLabel: 'Fechar',
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Raio.folha)),
    ),
    builder: folha,
  );
}

/// O conteúdo de uma folha de baixo, com o topo dos HTML.
class Folha extends StatelessWidget {
  const Folha({super.key, this.titulo, this.pega = true, required this.child});

  /// Sem título, a folha só tem a pega: o conteúdo traz o seu título e o
  /// seu «Cancelar» (Enviar).
  final String? titulo;

  /// Sem pega, o conteúdo começa mais acima (`3-ha-um-erro`,
  /// `4-parar-a-meio`).
  final bool pega;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Semantics(
        explicitChildNodes: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            Margem.ecra,
            pega ? 12 : 30,
            Margem.ecra,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (pega) ...[
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.cores.contorno,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (titulo case final titulo?)
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          titulo,
                          style: context.letra.destaque.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Transform.translate(
                      offset: const Offset(Topo.recuo, 0),
                      child: BotaoIcone(
                        icone: Icones.fechar,
                        rotulo: 'Fechar',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              // Com letra grande, o conteúdo desliza em vez de transbordar.
              Flexible(child: SingleChildScrollView(child: child)),
            ],
          ),
        ),
      ),
    );
  }
}
