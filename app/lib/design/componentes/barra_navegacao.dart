import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// As 5 abas do fluxo, pela ordem da barra.
enum Aba {
  inicio('Início', Icones.inicio),
  estudar('Estudar', Icones.estudar),
  jogar('Jogar', Icones.jogar),
  progresso('Progresso', Icones.progresso),
  perfil('Perfil', Icones.perfil);

  const Aba(this.rotulo, this.icone);

  final String rotulo;
  final String icone;
}

/// Barra de navegação de baixo: branca, 72 de altura, linha em cima. A aba
/// ativa tem uma pílula verde-clara atrás do ícone e o texto a negrito,
/// para não depender só da cor.
class BarraNavegacao extends StatelessWidget {
  const BarraNavegacao({
    super.key,
    required this.atual,
    required this.onEscolher,
  });

  final Aba atual;
  final ValueChanged<Aba> onEscolher;

  /// A linha de cima soma-se aos 72 (no HTML a altura é só do conteúdo).
  static const _linha = 1.0;

  static const _escalaMaxima = 1.3;

  @override
  Widget build(BuildContext context) {
    // A barra tem altura fixa: como as barras do Material, a letra cresce
    // até 130 %. Os nomes das abas também estão no leitor de ecrã.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _escalaMaxima,
      child: Semantics(
        container: true,
        label: 'Principal',
        child: Container(
          height: Altura.barraNavegacao + _linha,
          decoration: const BoxDecoration(
            color: CorExtra.branco,
            border: Border(
              top: BorderSide(color: Cor.linha, width: _linha),
            ),
          ),
          child: Row(
            children: [
              for (final aba in Aba.values)
                Expanded(
                  child: _ItemAba(
                    aba: aba,
                    ativa: aba == atual,
                    onTap: () => onEscolher(aba),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemAba extends StatelessWidget {
  const _ItemAba({required this.aba, required this.ativa, required this.onTap});

  final Aba aba;
  final bool ativa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = ativa ? Cor.texto : Cor.textoSecundario;
    return Tocavel(
      onTap: onTap,
      escolhido: ativa,
      rotulo: aba.rotulo,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ativa ? CorExtra.verdeClaro : null,
              borderRadius: BorderRadius.circular(Raio.aba),
            ),
            child: Icone(aba.icone, cor: cor, tamanho: 22),
          ),
          const SizedBox(height: 4),
          Text(
            aba.rotulo,
            style: Letra.pequena.copyWith(
              color: cor,
              fontWeight: ativa ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
