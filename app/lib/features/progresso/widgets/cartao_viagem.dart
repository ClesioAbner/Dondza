import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/viagem.dart';

/// O cartão branco da viagem por Moçambique: onde se chegou, o XP, a barra
/// da etapa, o que falta e um ponto por província.
///
/// Sem XP ainda, diz de onde parte a viagem e como se abre cada província.
class CartaoViagem extends StatelessWidget {
  const CartaoViagem(this.viagem, {super.key});

  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: viagem.porComecar ? _Comecar(viagem) : _Caminho(viagem),
    );
  }
}

/// «Chegaste à / Beira», a barra da etapa e os pontos das províncias.
class _Caminho extends StatelessWidget {
  const _Caminho(this.viagem);

  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    final cidade = viagem.actual;
    return MergeSemantics(
      child: Semantics(
        label: viagem.descricao,
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Viagem por Moçambique',
                      style: Letra.botao.copyWith(fontSize: 14),
                    ),
                  ),
                  Text(
                    '${viagem.xp} XP',
                    style: Letra.botao.copyWith(
                      fontSize: 14,
                      color: Cor.verdeEscuro,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Chegaste ${cidade.preposicao}',
                style: Letra.apoio.copyWith(color: Cor.textoSecundario),
              ),
              TituloAjustado(
                cidade.cidade,
                estilo: Letra.tituloAba.copyWith(
                  fontSize: 30,
                  letterSpacing: -1.2,
                ),
                menor: 22,
              ),
              const SizedBox(height: 10),
              BarraProgresso(
                valor: viagem.fraccao,
                rotulo: viagem.textoFalta,
                altura: 8,
                cor: Cor.laranja,
              ),
              const SizedBox(height: 8),
              Text(
                viagem.textoFalta,
                style: Letra.apoio.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Cor.texto,
                ),
              ),
              const SizedBox(height: 14),
              _Pontos(viagem),
            ],
          ),
        ),
      ),
    );
  }
}

/// Um ponto por província: verde as abertas, laranja a de agora, cinzento
/// as que faltam. O tamanho também muda, para não ser só a cor.
class _Pontos extends StatelessWidget {
  const _Pontos(this.viagem);

  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    // A frase do cartão já diz onde se está.
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < viagem.rota.length; i++)
            _Ponto(
              aberta: viagem.conquistada(i),
              actual: i == viagem.indiceActual && !viagem.completa,
            ),
        ],
      ),
    );
  }
}

class _Ponto extends StatelessWidget {
  const _Ponto({required this.aberta, required this.actual});

  final bool aberta;
  final bool actual;

  @override
  Widget build(BuildContext context) {
    final tamanho = actual ? 16.0 : 10.0;
    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: actual
            ? Cor.laranja
            : aberta
            ? Cor.verde
            : CorExtra.porAbrir,
        border: actual ? Border.all(color: CorExtra.branco, width: 3) : null,
        boxShadow: actual ? Sombra.suave : null,
      ),
    );
  }
}

/// Conta nova: de onde parte a viagem e como se abre cada província.
class _Comecar extends StatelessWidget {
  const _Comecar(this.viagem);

  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloAjustado(
          'A viagem começa em ${viagem.rota.first.cidade}',
          estilo: Letra.tituloAba.copyWith(fontSize: 24, letterSpacing: -1),
          menor: 20,
        ),
        const SizedBox(height: 6),
        Text(
          'Cada ${RegrasViagem.xpPorEtapa} XP abre uma província, '
          'até ${viagem.rota.last.cidade}.',
          style: Letra.corpo.copyWith(fontSize: 16, color: Cor.textoSecundario),
        ),
        const SizedBox(height: 14),
        _Pontos(viagem),
      ],
    );
  }
}
