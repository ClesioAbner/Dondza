import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/account/account_repository.dart';
import '../../core/account/phone_number.dart';
import '../../core/widgets/widgets.dart';
import 'sign_up_draft.dart';

/// A04 · Criar perfil, passo 1 de 3: nome e número de telemóvel.
class NomeNumeroScreen extends ConsumerStatefulWidget {
  const NomeNumeroScreen({super.key});

  @override
  ConsumerState<NomeNumeroScreen> createState() => _NomeNumeroState();
}

class _NomeNumeroState extends ConsumerState<NomeNumeroScreen> {
  late final _name = TextEditingController(
    text: ref.read(signUpDraftProvider).name,
  );
  late final _phone = TextEditingController(
    text: PhoneNumber.format(ref.read(signUpDraftProvider).phone ?? ''),
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().length >= 2 && PhoneNumber.isValid(_phone.text);

  Future<void> _send() async {
    final phone = PhoneNumber.digits(_phone.text);
    await ref.read(accountRepositoryProvider).sendCode(phone);
    ref.read(signUpDraftProvider.notifier).setNameAndPhone(_name.text, phone);
    if (mounted) context.push(AppRoutes.criarCodigo).ignore();
  }

  @override
  Widget build(BuildContext context) {
    void changed(String _) => setState(() {});
    return DzFormScreen(
      step: 1,
      title: 'Como te chamas?',
      subtitle: const Text('O teu nome aparece na liga e nas batalhas.'),
      onBack: () => context.popOrGo(AppRoutes.criarPerfil),
      actionLabel: 'Receber código',
      onAction: _valid ? _send : null,
      children: [
        const SizedBox(height: 22),
        DzTextField(
          label: 'Nome',
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: changed,
          leading: const DzIcon(
            DzIcons.user,
            size: 20,
            color: DzColors.onSurfaceVariant,
            strokeWidth: 1.8,
          ),
        ),
        const SizedBox(height: 20),
        PhoneField(
          controller: _phone,
          onChanged: changed,
          onSubmitted: (_) => _valid ? _send() : null,
        ),
      ],
    );
  }
}
