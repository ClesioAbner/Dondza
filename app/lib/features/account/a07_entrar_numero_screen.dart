import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../core/account/account_repository.dart';
import '../../core/account/phone_number.dart';
import '../../core/widgets/widgets.dart';
import 'sign_up_draft.dart';

/// A07 · Entrar com o número: pede o telemóvel e envia o código (A08).
class EntrarNumeroScreen extends ConsumerStatefulWidget {
  const EntrarNumeroScreen({super.key});

  @override
  ConsumerState<EntrarNumeroScreen> createState() => _EntrarNumeroState();
}

class _EntrarNumeroState extends ConsumerState<EntrarNumeroScreen> {
  final _phone = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool get _valid => PhoneNumber.isValid(_phone.text);

  Future<void> _send() async {
    final phone = PhoneNumber.digits(_phone.text);
    await ref.read(accountRepositoryProvider).sendCode(phone);
    ref.read(signUpDraftProvider.notifier).setNameAndPhone('', phone);
    if (mounted) context.push(AppRoutes.entrarCodigo).ignore();
  }

  @override
  Widget build(BuildContext context) {
    return DzFormScreen(
      title: 'Qual é o teu número?',
      subtitle: const Text('Enviamos um código por SMS para entrares.'),
      onBack: () => context.popOrGo(AppRoutes.entrar),
      actionLabel: 'Receber código',
      onAction: _valid ? _send : null,
      children: [
        const SizedBox(height: 20),
        PhoneField(
          controller: _phone,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _valid ? _send() : null,
        ),
      ],
    );
  }
}
