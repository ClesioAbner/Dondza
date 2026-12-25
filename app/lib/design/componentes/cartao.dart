import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Cartão branco do design novo: cantos de 20 e sombra suave.
class Cartao extends StatelessWidget {
  const Cartao({
    super.key,
    required this.child,
    this.onTap,
    this.rotulo,
    this.altura,
    this.padding = EdgeInsets.zero,
    this.sombra = Sombra.cartao,
  });

  final Widget child;

  /// Com ele o cartão inteiro é um botão.
  final VoidCallback? onTap;

  /// Texto para o leitor de ecrã, quando o cartão é um botão.
  final String? rotulo;

  final double? altura;
  final EdgeInsetsGeometry padding;

  /// A sombra da Home, ou [Sombra.suave] nos cartões do Perfil.
  final List<BoxShadow> sombra;

  @override
  Widget build(BuildContext context) {
    final cartao = Container(
      height: altura,
      padding: padding,
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: sombra,
      ),
      child: child,
    );
    if (onTap == null) return cartao;
    return Tocavel(onTap: onTap, rotulo: rotulo, child: cartao);
  }
}

/// Cartão de uma disciplina (Home): imagem de 48 e o nome por baixo.
/// [CartaoDisciplina.verTodas] é o último, com o «+».
class CartaoDisciplina extends StatelessWidget {
  const CartaoDisciplina({
    super.key,
    required this.nome,
    required String this.imagem,
    required this.onTap,
  });

  const CartaoDisciplina.verTodas({super.key, required this.onTap})
    : nome = 'Ver todas',
      imagem = null;

  final String nome;
  final VoidCallback onTap;

  /// Caminho em `assets/img/`; `null` desenha o «+».
  final String? imagem;

  static const _altura = 92.0;

  @override
  Widget build(BuildContext context) {
    final imagem = this.imagem;
    return Cartao(
      altura: _altura,
      onTap: onTap,
      rotulo: nome,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (imagem != null)
            Image.asset(imagem, width: 48, height: 48, fit: BoxFit.contain)
          else
            const _Mais(),
          const SizedBox(height: 4),
          Text(nome, style: Letra.pequena, maxLines: 1),
        ],
      ),
    );
  }
}

/// O «+» de «Ver todas»: quadrado de 42 com cantos de 14.
class _Mais extends StatelessWidget {
  const _Mais();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Cor.superficie,
        borderRadius: BorderRadius.circular(Raio.botaoCartao),
      ),
      child: const Icone(Icones.mais, cor: Cor.verde, tamanho: 22),
    );
  }
}
