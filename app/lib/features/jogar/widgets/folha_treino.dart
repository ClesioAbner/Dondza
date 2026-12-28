import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Quantas perguntas pode ter um treino.
const quantidadesTreino = [5, 10, 20];

/// O que se pediu em «Treino rápido».
typedef PedidoTreino = ({String disciplina, int quantidade});

/// «Praticar sozinho»: a folha «Treino rápido», com a disciplina e quantas
/// perguntas ([quantidade] já escolhida). Devolve o pedido em «Começar
/// treino», ou `null` se fechou.
Future<PedidoTreino?> abrirFolhaTreino(
  BuildContext context, {
  int quantidade = 5,
}) {
  return abrirFolha<PedidoTreino>(
    context,
    titulo: 'Treino rápido',
    conteudo: (_) => _EscolhasTreino(quantidade: quantidade),
  );
}

class _EscolhasTreino extends StatefulWidget {
  const _EscolhasTreino({required this.quantidade});

  final int quantidade;

  @override
  State<_EscolhasTreino> createState() => _EstadoEscolhasTreino();
}

class _EstadoEscolhasTreino extends State<_EscolhasTreino> {
  /// As disciplinas do treino (os ids do banco).
  static const _disciplinas = [
    (valor: 'mat', texto: 'Matemática'),
    (valor: 'por', texto: 'Português'),
    (valor: 'fis', texto: 'Física'),
  ];

  /// As quantidades do treino (também os cartões do Jogar).
  static final _quantidades = [
    for (final n in quantidadesTreino) (valor: n, texto: '$n'),
  ];

  var _disciplina = 'mat';
  late var _quantidade = widget.quantidade;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Disciplina',
          opcoes: _disciplinas,
          escolhida: _disciplina,
          onEscolher: (d) => setState(() => _disciplina = d),
        ),
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Perguntas',
          opcoes: _quantidades,
          escolhida: _quantidade,
          onEscolher: (n) => setState(() => _quantidade = n),
        ),
        const SizedBox(height: 20),
        Botao(
          'Começar treino',
          relevo: true,
          onTap: () =>
              Navigator.of(context)
                  .pop((disciplina: _disciplina, quantidade: _quantidade)),
        ),
      ],
    );
  }
}
