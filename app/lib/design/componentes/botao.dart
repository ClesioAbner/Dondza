import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Botão do design novo, em dois estilos:
///
/// - [Botao.new]: o principal, verde, a toda a largura («Verificar»).
///   Desligado fica a 45 % de opacidade.
/// - [Botao.claro]: branco sobre fundo verde, à medida do texto
///   («Continuar» do cartão da Home).
class Botao extends StatelessWidget {
  const Botao(this.texto, {super.key, required this.onTap, this.icone})
    : _claro = false;

  const Botao.claro(this.texto, {super.key, required this.onTap, this.icone})
    : _claro = true;

  final String texto;

  /// `null` desliga o botão.
  final VoidCallback? onTap;

  /// Ícone de [Icones] antes do texto.
  final String? icone;

  final bool _claro;

  /// `opacity: 0.45` dos HTML.
  static const _opacidadeDesligado = 0.45;

  @override
  Widget build(BuildContext context) {
    final botao = _claro ? _buildClaro() : _buildPrincipal();
    return Tocavel(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? _opacidadeDesligado : 1,
        child: botao,
      ),
    );
  }

  Widget _buildPrincipal() {
    return Container(
      height: Altura.botao,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Cor.verde,
        borderRadius: BorderRadius.circular(Raio.botao),
      ),
      child: _conteudo(
        Letra.botao.copyWith(color: CorExtra.branco),
        CorExtra.branco,
      ),
    );
  }

  Widget _buildClaro() {
    return Container(
      height: Altura.toque,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.botaoCartao),
      ),
      child: _conteudo(
        Letra.botao.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: Cor.verdeEscuro,
        ),
        Cor.verdeEscuro,
      ),
    );
  }

  Widget _conteudo(TextStyle estilo, Color cor) {
    final icone = this.icone;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icone != null) ...[
          Icone(icone, cor: cor, tamanho: 16),
          const SizedBox(width: 8),
        ],
        Text(texto, style: estilo),
      ],
    );
  }
}
