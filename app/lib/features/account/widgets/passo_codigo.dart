import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/account/telemovel.dart';
import '../../../core/widgets/componentes.dart';

/// Corpo comum do A08 e do H37: o texto com o número, os 6 quadrados e
/// «Reenviar em 0:45» com «Mudar número».
class PassoCodigo extends StatefulWidget {
  const PassoCodigo({
    super.key,
    required this.phone,
    required this.controller,
    required this.onResend,
    required this.onChangeNumber,
    this.onCompleted,
    this.error = false,
  });

  final String phone;
  final TextEditingController controller;
  final VoidCallback onResend;
  final VoidCallback onChangeNumber;
  final ValueChanged<String>? onCompleted;

  /// O último código estava errado.
  final bool error;

  /// Tempo até se poder pedir outro código.
  static const resendAfter = Duration(seconds: 45);

  @override
  State<PassoCodigo> createState() => _EstadoPassoCodigo();
}

class _EstadoPassoCodigo extends State<PassoCodigo> {
  Timer? _timer;
  late int _secondsLeft;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _restart() {
    _secondsLeft = PassoCodigo.resendAfter.inSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) timer.cancel();
    });
  }

  void _resend() {
    widget.onResend();
    setState(_restart);
  }

  @override
  Widget build(BuildContext context) {
    final small = Tipografia.body.copyWith(
      fontSize: 14,
      color: Cores.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        CampoCodigo(
          controller: widget.controller,
          onCompleted: widget.onCompleted,
        ),
        if (widget.error) ...[
          const SizedBox(height: 10),
          Row(
            spacing: 6,
            children: [
              const Icone(Icones.close, size: 16, color: Cores.error),
              Text(
                'Código errado. Tenta outra vez.',
                style: small.copyWith(color: Cores.error),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (_secondsLeft > 0)
              Text.rich(
                style: small,
                TextSpan(
                  children: [
                    const TextSpan(text: 'Reenviar em '),
                    TextSpan(
                      text: _clock(_secondsLeft),
                      style: const TextStyle(
                        color: Cores.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )
            else
              BotaoLigacao(label: 'Reenviar código', onPressed: _resend),
            BotaoLigacao(
              label: 'Mudar número',
              onPressed: widget.onChangeNumber,
            ),
          ],
        ),
      ],
    );
  }

  /// 45 → «0:45».
  static String _clock(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// «Enviámos 6 números por SMS para +258 84 123 4567.»
class TextoCodigoEnviado extends StatelessWidget {
  const TextoCodigoEnviado({super.key, required this.phone});

  final String phone;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Enviámos 6 números por SMS para '),
          // Sem quebra de linha dentro do número.
          TextSpan(
            text: Telemovel.international(phone).replaceAll(' ', '\u00A0'),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
