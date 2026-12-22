import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../core/account/account_repository.dart';
import '../../core/widgets/widgets.dart';
import 'sign_up_draft.dart';
import 'widgets/code_step.dart';

/// H37 · Criar perfil, passo 2 de 3: confirmar o número com o código.
class ConfirmarNumeroScreen extends ConsumerStatefulWidget {
  const ConfirmarNumeroScreen({super.key});

  @override
  ConsumerState<ConfirmarNumeroScreen> createState() => _ConfirmarState();
}

class _ConfirmarState extends ConsumerState<ConfirmarNumeroScreen> {
  final _code = TextEditingController();
  bool _error = false;

  @override
  void initState() {
    super.initState();
    // O botão só fica ativo com os 6 números.
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final phone = ref.read(signUpDraftProvider).phone ?? '';
    final ok = await ref
        .read(accountRepositoryProvider)
        .checkCode(phone, _code.text);
    if (!mounted) return;
    if (ok) {
      context.push(AppRoutes.meta).ignore();
    } else {
      setState(() => _error = true);
      _code.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(signUpDraftProvider.select((d) => d.phone)) ?? '';
    return DzFormScreen(
      step: 2,
      title: 'Confirma o teu número',
      subtitle: CodeSentText(phone: phone),
      onBack: () => context.popOrGo(AppRoutes.criarConta),
      actionLabel: 'Confirmar',
      onAction: _code.text.length == 6 ? _confirm : null,
      children: [
        CodeStep(
          phone: phone,
          controller: _code,
          error: _error,
          onCompleted: (_) => setState(() => _error = false),
          onResend: () =>
              ref.read(accountRepositoryProvider).sendCode(phone).ignore(),
          onChangeNumber: () => context.popOrGo(AppRoutes.criarConta),
        ),
      ],
    );
  }
}
