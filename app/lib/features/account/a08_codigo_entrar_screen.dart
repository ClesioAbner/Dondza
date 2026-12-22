import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../core/account/account_controller.dart';
import '../../core/account/account_repository.dart';
import '../../core/widgets/widgets.dart';
import 'sign_up_draft.dart';
import 'widgets/code_step.dart';

/// A08 · Código para entrar: os 6 números do SMS e «Entrar» (trilha).
class CodigoEntrarScreen extends ConsumerStatefulWidget {
  const CodigoEntrarScreen({super.key});

  @override
  ConsumerState<CodigoEntrarScreen> createState() => _CodigoEntrarState();
}

class _CodigoEntrarState extends ConsumerState<CodigoEntrarScreen> {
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

  String get _phone => ref.read(signUpDraftProvider).phone ?? '';

  Future<void> _enter() async {
    final repository = ref.read(accountRepositoryProvider);
    if (!await repository.checkCode(_phone, _code.text)) {
      setState(() => _error = true);
      _code.clear();
      return;
    }
    final profile = await repository.findByPhone(_phone);
    if (!mounted) return;
    if (profile == null) {
      // Ainda não há perfil com este número: cria-se um.
      context.pushReplacement(AppRoutes.criarConta);
      return;
    }
    ref.read(accountProvider.notifier).signIn(profile);
    context.go(AppRoutes.trilha);
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(signUpDraftProvider.select((d) => d.phone)) ?? '';
    return DzFormScreen(
      title: 'Escreve o código',
      subtitle: CodeSentText(phone: phone),
      onBack: () => context.popOrGo(AppRoutes.entrarNumero),
      actionLabel: 'Entrar',
      onAction: _code.text.length == 6 ? _enter : null,
      children: [
        CodeStep(
          phone: phone,
          controller: _code,
          error: _error,
          onCompleted: (_) => setState(() => _error = false),
          onResend: () =>
              ref.read(accountRepositoryProvider).sendCode(phone).ignore(),
          onChangeNumber: () => context.popOrGo(AppRoutes.entrarNumero),
        ),
      ],
    );
  }
}
