import 'package:material_ui/material_ui.dart';

import '../cores_tema.dart';
import 'botao.dart';
import 'imagem.dart';

/// Os estados de um ecrã com dados (regras do fluxo): a carregar e erro.
/// Os estados vazios e sem rede de cada ecrã vêm com o seu desenho.

/// A carregar: o círculo verde ao centro. Só para uma acção a meio (entrar
/// numa sala com o código); um ecrã a carregar mostra o seu esqueleto
/// ([ZonaEsqueleto]), com a forma do que vai aparecer.
class ACarregar extends StatelessWidget {
  const ACarregar({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A carregar',
      liveRegion: true,
      child: Center(
        child: SizedBox.square(
          dimension: 32,
          child: CircularProgressIndicator(
            color: context.cores.verde,
            backgroundColor: context.cores.linha,
            strokeWidth: 3,
          ),
        ),
      ),
    );
  }
}

/// Erro ao carregar: o Dondo, uma frase e «Tentar outra vez».
class ErroCarregar extends StatelessWidget {
  const ErroCarregar({super.key, required this.onTentar});

  final VoidCallback onTentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Imagem('masc_ups.png', largura: 140, altura: 140),
          const SizedBox(height: 16),
          Text(
            'Não foi possível carregar.',
            textAlign: TextAlign.center,
            style: context.letra.tituloCartao,
          ),
          const SizedBox(height: 6),
          Text(
            'Confirma a ligação e tenta outra vez.',
            textAlign: TextAlign.center,
            style: context.letra.corpo,
          ),
          const SizedBox(height: 20),
          Botao.contorno('Tentar outra vez', onTap: onTentar),
        ],
      ),
    );
  }
}
