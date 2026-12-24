import 'package:flutter/widgets.dart';

import '../../../core/imagens.dart';
import '../../../design/design.dart';
import '../domain/resumo_inicio.dart';

/// Topo da Home: foto do aluno, «Olá!», a meta do dia e a chama dos dias
/// seguidos.
class CabecalhoInicio extends StatelessWidget {
  const CabecalhoInicio({
    super.key,
    required this.resumo,
    required this.onPerfil,
  });

  final ResumoInicio resumo;
  final VoidCallback onPerfil;

  @override
  Widget build(BuildContext context) {
    // Altura mínima de 56: com a letra grande do sistema o texto pode
    // precisar de mais.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Tocavel(
            onTap: onPerfil,
            rotulo: 'O teu perfil',
            child: _Foto(Imagens.photo(resumo.foto)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: const Text('Olá!', style: Letra.titulo),
                ),
                Text(resumo.textoMeta, style: Letra.apoio),
              ],
            ),
          ),
          _Sequencia(dias: resumo.diasSeguidos, rotulo: resumo.textoSequencia),
        ],
      ),
    );
  }
}

/// Foto redonda de 48 com anel branco de 2 e verde de 2 (por fora, como o
/// `box-shadow` dos HTML: não ocupa espaço).
class _Foto extends StatelessWidget {
  const _Foto(this.caminho);

  final String caminho;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Cor.verde, spreadRadius: 4),
          BoxShadow(color: CorExtra.branco, spreadRadius: 2),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          caminho,
          fit: BoxFit.cover,
          semanticLabel: 'Fotografia de perfil',
        ),
      ),
    );
  }
}

/// A chama laranja com o número de dias seguidos.
class _Sequencia extends StatelessWidget {
  const _Sequencia({required this.dias, required this.rotulo});

  final int dias;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rotulo,
      excludeSemantics: true,
      child: Container(
        height: 36,
        padding: const EdgeInsets.only(left: 10, right: 14),
        decoration: BoxDecoration(
          color: CorExtra.laranjaFundo,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icone(Icones.chama, cor: Cor.laranja, tamanho: 20),
            const SizedBox(width: 4),
            Text(
              '$dias',
              style: Letra.botao.copyWith(
                fontWeight: FontWeight.w800,
                color: CorExtra.laranjaTexto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
