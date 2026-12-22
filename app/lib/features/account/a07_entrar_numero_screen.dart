import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/account/telemovel.dart';
import '../../core/widgets/componentes.dart';
import 'rascunho_conta.dart';

/// A07 · Entrar com o número: pede o telemóvel e envia o código (A08).
class EcraEntrarNumero extends ConsumerStatefulWidget {
  const EcraEntrarNumero({super.key});

  @override
  ConsumerState<EcraEntrarNumero> createState() => _EstadoEntrarNumero();
}

class _EstadoEntrarNumero extends ConsumerState<EcraEntrarNumero> {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool get _valid => Telemovel.isValid(_phone.text);

  Future<void> _send() async {
    final phone = Telemovel.digits(_phone.text);
    await ref.read(repositorioContaProvider).sendCode(phone);
    ref.read(rascunhoContaProvider.notifier).setNameAndPhone('', phone);
    if (mounted) context.push(Rotas.entrarCodigo).ignore();
  }

  @override
  Widget build(BuildContext context) {
    return EcraFormulario(
      title: 'Qual é o teu número?',
      subtitle: const Text('Enviamos um código por SMS para entrares.'),
      onBack: () => context.popOrGo(Rotas.entrar),
      actionLabel: 'Receber código',
      onAction: _valid ? _send : null,
      children: [
        const SizedBox(height: 20),
        CampoTelemovel(
          controller: _phone,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _valid ? _send() : null,
        ),
      ],
    );
  }
}
