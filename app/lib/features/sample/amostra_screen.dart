import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import 'sections/secao_botoes.dart';
import 'sections/secao_campos.dart';
import 'sections/secao_licao.dart';
import 'sections/secao_resposta.dart';
import 'sections/secao_salto_trilha.dart';
import 'sections/secao_trilha.dart';

/// `/amostra`: todos os componentes da secção 7 do HANDOFF, para comparar
/// com as pranchas `reference/DsComp1` e `DsComp2` e com os ecrãs.
class EcraAmostra extends StatelessWidget {
  const EcraAmostra({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Amostra de componentes', style: Tipografia.title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
        children: const [
          SecaoBotoes(),
          SecaoLicao(),
          SecaoResposta(),
          SecaoTrilha(),
          SecaoCampos(),
          SecaoSaltoTrilha(),
        ],
      ),
    );
  }
}
