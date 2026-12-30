import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../data/repositorio_mensagens.dart';

/// A folha da Ajuda das Definições: escrever um problema ou uma sugestão e
/// enviar. Devolve `true` se enviou, ou `null` se fechou a folha.
Future<bool?> abrirFolhaMensagem(BuildContext context, TipoMensagem tipo) =>
    abrirFolha<bool>(
      context,
      titulo: switch (tipo) {
        TipoMensagem.problema => 'Reportar um problema',
        TipoMensagem.sugestao => 'Dar uma sugestão',
      },
      conteudo: (_) => _Mensagem(tipo),
    );

class _Mensagem extends ConsumerStatefulWidget {
  const _Mensagem(this.tipo);

  final TipoMensagem tipo;

  @override
  ConsumerState<_Mensagem> createState() => _EstadoMensagem();
}

class _EstadoMensagem extends ConsumerState<_Mensagem> {
  final _campo = TextEditingController();
  var _aEnviar = false;
  String? _erro;

  bool get _escrito => _campo.text.trim().isNotEmpty;

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() {
      _aEnviar = true;
      _erro = null;
    });
    try {
      await ref
          .read(repositorioMensagensProvider)
          .enviar(widget.tipo, _campo.text.trim());
      if (mounted) Navigator.of(context).pop(true);
    } on Object {
      if (mounted) setState(() => _erro = 'Sem ligação. Tenta outra vez.');
    } finally {
      if (mounted) setState(() => _aEnviar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final erro = _erro;
    final (explicacao, dica) = switch (widget.tipo) {
      TipoMensagem.problema => (
        'Diz-nos o que aconteceu e em que ecrã estavas.',
        'O que correu mal?',
      ),
      TipoMensagem.sugestao => (
        'Que ideia tens para o Dondza ficar melhor?',
        'A tua ideia',
      ),
    };
    return Padding(
      // O teclado não tapa a caixa nem o botão.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          Text(explicacao, style: context.letra.corpo),
          const SizedBox(height: 12),
          CampoResposta(
            controller: _campo,
            ativo: !_aEnviar,
            dica: dica,
            rotulo: dica,
            onChanged: (_) => setState(() => _erro = null),
          ),
          if (erro != null) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                erro,
                style: context.letra.apoio.copyWith(
                  color: context.cores.laranjaTexto,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Botao(
            _aEnviar ? 'A enviar…' : 'Enviar',
            onTap: _escrito && !_aEnviar ? _enviar : null,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
