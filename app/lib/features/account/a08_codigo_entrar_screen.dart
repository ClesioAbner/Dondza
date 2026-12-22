import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/widgets/componentes.dart';
import 'rascunho_conta.dart';
import 'widgets/passo_codigo.dart';

/// A08 · Código para entrar: os 6 números do SMS e «Entrar» (trilha).
class EcraCodigoEntrar extends ConsumerStatefulWidget {
  const EcraCodigoEntrar({super.key});

  @override
  ConsumerState<EcraCodigoEntrar> createState() => _EstadoCodigoEntrar();
}

class _EstadoCodigoEntrar extends ConsumerState<EcraCodigoEntrar> {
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

  String get _phone => ref.read(rascunhoContaProvider).phone ?? '';

  Future<void> _enter() async {
    final repository = ref.read(repositorioContaProvider);
    if (!await repository.checkCode(_phone, _code.text)) {
      setState(() => _error = true);
      _code.clear();
      return;
    }
    final profile = await repository.findByPhone(_phone);
    if (!mounted) return;
    if (profile == null) {
      // Ainda não há perfil com este número: cria-se um.
      context.pushReplacement(Rotas.criarConta);
      return;
    }
    ref.read(contaProvider.notifier).signIn(profile);
    context.go(Rotas.trilha);
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(rascunhoContaProvider.select((d) => d.phone)) ?? '';
    return EcraFormulario(
      title: 'Escreve o código',
      subtitle: TextoCodigoEnviado(phone: phone),
      onBack: () => context.popOrGo(Rotas.entrarNumero),
      actionLabel: 'Entrar',
      onAction: _code.text.length == 6 ? _enter : null,
      children: [
        PassoCodigo(
          phone: phone,
          controller: _code,
          error: _error,
          onCompleted: (_) => setState(() => _error = false),
          onResend: () =>
              ref.read(repositorioContaProvider).sendCode(phone).ignore(),
          onChangeNumber: () => context.popOrGo(Rotas.entrarNumero),
        ),
      ],
    );
  }
}
