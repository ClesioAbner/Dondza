import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// O que se pediu em «Treino rápido».
typedef PedidoTreino = ({String disciplina, int quantidade});

/// Praticar: a folha «Treino rápido», com a disciplina e quantas
/// perguntas. Devolve o pedido em «Começar treino», ou `null` se fechou.
Future<PedidoTreino?> abrirFolhaTreino(BuildContext context) {
  return abrirFolha<PedidoTreino>(
    context,
    titulo: 'Treino rápido',
    conteudo: (_) => const _EscolhasTreino(),
  );
}

class _EscolhasTreino extends StatefulWidget {
  const _EscolhasTreino();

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

  static const _quantidades = [
    (valor: 5, texto: '5'),
    (valor: 10, texto: '10'),
    (valor: 20, texto: '20'),
  ];

  var _disciplina = 'mat';
  var _quantidade = 5;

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
