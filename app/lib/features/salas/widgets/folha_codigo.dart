import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../data/repositorio_salas.dart';
import '../domain/sala.dart';

/// Codigo_Sala: «Entrar numa sala» com o código de 6 algarismos. Devolve a
/// sala em que entrou, ou `null` se fechou a folha.
Future<Sala?> abrirFolhaCodigo(BuildContext context) => abrirFolha<Sala>(
  context,
  titulo: 'Entrar numa sala',
  conteudo: (_) => const _EntrarComCodigo(),
);

class _EntrarComCodigo extends ConsumerStatefulWidget {
  const _EntrarComCodigo();

  @override
  ConsumerState<_EntrarComCodigo> createState() => _EstadoEntrar();
}

class _EstadoEntrar extends ConsumerState<_EntrarComCodigo> {
  final _campo = TextEditingController();
  var _aEntrar = false;
  String? _erro;

  String get _algarismos => _campo.text.replaceAll(' ', '');
  bool get _completo => _algarismos.length == Sala.algarismos;

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    setState(() {
      _aEntrar = true;
      _erro = null;
    });
    try {
      final sala = await ref.read(repositorioSalasProvider).entrar(_algarismos);
      if (mounted) Navigator.of(context).pop(sala);
    } on SalaNaoEncontrada {
      if (mounted) {
        setState(() => _erro = 'Não há nenhuma sala com este código.');
      }
    } on SalaCheia {
      if (mounted) setState(() => _erro = 'Esta sala já está cheia.');
    } on Object {
      if (mounted) setState(() => _erro = 'Sem ligação. Tenta outra vez.');
    } finally {
      if (mounted) setState(() => _aEntrar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final erro = _erro;
    return Padding(
      // O teclado não tapa o campo nem o botão.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const Text('Código de 6 dígitos', style: Letra.contador),
          const SizedBox(height: 8),
          _CampoCodigo(
            controlador: _campo,
            onMudar: () => setState(() => _erro = null),
            onFim: _completo && !_aEntrar ? _entrar : null,
          ),
          if (erro != null) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                erro,
                style: Letra.apoio.copyWith(color: CorExtra.laranjaTexto),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Botao(
            'Entrar',
            relevo: true,
            onTap: _completo && !_aEntrar ? _entrar : null,
          ),
        ],
      ),
    );
  }
}

/// O campo grande do código: só algarismos, «482 915».
class _CampoCodigo extends StatelessWidget {
  const _CampoCodigo({
    required this.controlador,
    required this.onMudar,
    required this.onFim,
  });

  final TextEditingController controlador;
  final VoidCallback onMudar;
  final VoidCallback? onFim;

  static const _altura = 64.0;

  @override
  Widget build(BuildContext context) {
    const borda = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(Raio.botao)),
      borderSide: BorderSide(color: Cor.verde, width: 2),
    );
    return SizedBox(
      height: _altura,
      child: TextField(
        controller: controlador,
        autofocus: true,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        expands: true,
        maxLines: null,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(Sala.algarismos),
          const _FormatoCodigo(),
        ],
        onChanged: (_) => onMudar(),
        onSubmitted: (_) => onFim?.call(),
        style: Letra.titulo.copyWith(fontSize: 28, letterSpacing: 2.8),
        cursorColor: Cor.verde,
        decoration: const InputDecoration(
          filled: true,
          fillColor: CorExtra.branco,
          contentPadding: EdgeInsets.zero,
          border: borda,
          enabledBorder: borda,
          focusedBorder: borda,
          semanticCounterText: '',
          hintText: '000 000',
          hintStyle: TextStyle(color: CorExtra.contorno),
        ),
      ),
    );
  }
}

/// Põe um espaço depois do 3.º algarismo: «482915» → «482 915».
class _FormatoCodigo extends TextInputFormatter {
  const _FormatoCodigo();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final texto = Sala.formatarCodigo(newValue.text.replaceAll(' ', ''));
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
