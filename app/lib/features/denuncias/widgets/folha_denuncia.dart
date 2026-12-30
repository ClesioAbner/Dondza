import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/denuncia.dart';

/// Abre «O que se passa com esta pergunta?» (`3-ha-um-erro`). Devolve o
/// motivo escolhido, ou `null` com «Cancelar». «Não é do meu documento»
/// só aparece numa pergunta de um [documento].
Future<MotivoDenuncia?> abrirFolhaDenuncia(
  BuildContext context, {
  bool documento = false,
}) => abrirFolha<MotivoDenuncia>(
  context,
  pega: false,
  conteudo: (_) => _EscolherMotivo(MotivoDenuncia.para(documento: documento)),
);

/// O texto depois de enviar; a pessoa continua onde estava.
const obrigadoDenuncia = 'Obrigado. Vamos ver.';

class _EscolherMotivo extends StatefulWidget {
  const _EscolherMotivo(this.motivos);

  final List<MotivoDenuncia> motivos;

  @override
  State<_EscolherMotivo> createState() => _EstadoEscolherMotivo();
}

class _EstadoEscolherMotivo extends State<_EscolherMotivo> {
  MotivoDenuncia? _escolhido;

  static TextStyle _titulo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.8,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    final escolhido = _escolhido;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'O que se passa com esta pergunta?',
            style: _titulo(context),
          ),
        ),
        const SizedBox(height: 18),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.cores.cartao,
            borderRadius: BorderRadius.circular(Raio.lista),
            border: Border.all(color: context.cores.contornoBloco),
          ),
          child: Column(
            children: [
              for (final (i, motivo) in widget.motivos.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.cores.contornoBloco,
                  ),
                _Motivo(
                  motivo.texto,
                  escolhido: motivo == escolhido,
                  onTap: () => setState(() => _escolhido = motivo),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Botao(
          'Enviar',
          onTap: escolhido == null
              ? null
              : () => Navigator.of(context).pop(escolhido),
        ),
        const SizedBox(height: 4),
        Botao.texto('Cancelar', onTap: () => Navigator.of(context).pop()),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Uma linha com o texto e o círculo de escolha à direita.
class _Motivo extends StatelessWidget {
  const _Motivo(this.texto, {required this.escolhido, required this.onTap});

  final String texto;
  final bool escolhido;
  final VoidCallback onTap;

  static const _circulo = 24.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      escolhido: escolhido,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Altura.linha),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  texto,
                  style: context.letra.tituloCartao.copyWith(
                    fontSize: 17,
                    fontWeight: escolhido ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: context.semMovimento
                    ? Duration.zero
                    : Movimento.interruptor,
                width: _circulo,
                height: _circulo,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.cores.cartao,
                  border: Border.all(
                    color: escolhido
                        ? context.cores.verde
                        : context.cores.contorno,
                    width: escolhido ? 7 : 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
