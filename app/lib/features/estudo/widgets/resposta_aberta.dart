import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../controlador_estudo.dart';
import '../domain/estudo.dart';
import '../domain/sessao_estudo.dart';

/// A caixa da resposta de uma pergunta aberta (Aberta). Depois de
/// «Comparar resposta» já não se escreve.
class RespostaAberta extends StatefulWidget {
  const RespostaAberta({
    super.key,
    required this.sessao,
    required this.controlador,
  });

  final SessaoEstudo sessao;
  final ControladorEstudo controlador;

  @override
  State<RespostaAberta> createState() => _EstadoRespostaAberta();
}

class _EstadoRespostaAberta extends State<RespostaAberta> {
  late final _texto = TextEditingController(text: widget.sessao.texto);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CampoResposta(
      controller: _texto,
      ativo: !widget.sessao.verificada,
      onChanged: widget.controlador.escrever,
    );
  }
}

/// Depois de comparar: se a resposta está certa e o que diz o documento.
class RespostaDocumento extends StatelessWidget {
  const RespostaDocumento({super.key, required this.correcao});

  final CorrecaoAberta correcao;

  @override
  Widget build(BuildContext context) {
    final certa = correcao.certa;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            certa ? 'Certo!' : 'Compara com a resposta do documento.',
            style: Letra.seccao.copyWith(
              fontSize: 14,
              color: certa ? Cor.verde : CorExtra.laranjaTexto,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Cor.superficie,
            borderRadius: BorderRadius.circular(Raio.opcao),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Resposta do documento',
                style: Letra.rotulo.copyWith(color: Cor.textoSecundario),
              ),
              const SizedBox(height: 4),
              Text(
                correcao.respostaModelo,
                style: Letra.corpo.copyWith(color: Cor.texto),
              ),
            ],
          ),
        ).entrar(context),
      ],
    );
  }
}
