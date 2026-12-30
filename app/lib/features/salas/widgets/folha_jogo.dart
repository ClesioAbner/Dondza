import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/sala.dart';

/// «O que vão jogar?» (`6-sala-mudar-o-jogo`, só para quem criou a sala):
/// as perguntas misturadas ou as bandeiras. Devolve o jogo escolhido em
/// «Guardar», ou `null` se a folha se fechou. Quem já está na sala vê a
/// mudança logo.
Future<ConfigSala?> abrirFolhaJogo(
  BuildContext context, {
  required ConfigSala atual,
}) {
  return abrirFolha<ConfigSala>(
    context,
    pega: false,
    conteudo: (_) => _EscolhaJogo(atual: atual),
  );
}

class _EscolhaJogo extends StatefulWidget {
  const _EscolhaJogo({required this.atual});

  final ConfigSala atual;

  @override
  State<_EscolhaJogo> createState() => _EstadoEscolhaJogo();
}

class _EstadoEscolhaJogo extends State<_EscolhaJogo> {
  /// Os dois jogos, pela ordem da folha.
  static const _jogos = [ConfigSala(), ConfigSala.bandeiras()];

  late var _escolhido = widget.atual.bandeiras ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'O que vão jogar?',
            style: context.letra.titulo.copyWith(fontSize: 24),
          ),
        ),
        const SizedBox(height: 16),
        ListaEscolha(
          tamanhoLetra: 17,
          alturaLinha: 80,
          opcoes: const [
            LinhaEscolha(
              'Perguntas misturadas',
              subtitulo: 'Dos passos que todos já passaram',
              icone: IconeModo('modo_sozinho.svg'),
            ),
            LinhaEscolha(
              'Bandeiras',
              subtitulo: '10 países, dos mais perto aos mais longe',
              icone: IconeModo('fl_mz.svg', bandeira: true),
            ),
          ],
          escolhida: _escolhido,
          onEscolher: (i) => setState(() => _escolhido = i),
        ),
        const SizedBox(height: 20),
        Botao(
          'Guardar',
          onTap: () => Navigator.of(context).pop(_jogos[_escolhido]),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
