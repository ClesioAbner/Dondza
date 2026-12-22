import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/widgets/componentes.dart';
import 'rascunho_conta.dart';
import 'widgets/passo_codigo.dart';

/// H37 · Criar perfil, passo 2 de 3: confirmar o número com o código.
class EcraConfirmarNumero extends ConsumerStatefulWidget {
  const EcraConfirmarNumero({super.key});

  @override
  ConsumerState<EcraConfirmarNumero> createState() => _EstadoConfirmar();
}

class _EstadoConfirmar extends ConsumerState<EcraConfirmarNumero> {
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
    final phone = ref.read(rascunhoContaProvider).phone ?? '';
    final ok = await ref
        .read(repositorioContaProvider)
        .checkCode(phone, _code.text);
    if (!mounted) return;
    if (ok) {
      context.push(Rotas.meta).ignore();
    } else {
      setState(() => _error = true);
      _code.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(rascunhoContaProvider.select((d) => d.phone)) ?? '';
    return EcraFormulario(
      step: 2,
      title: 'Confirma o teu número',
      subtitle: TextoCodigoEnviado(phone: phone),
      onBack: () => context.popOrGo(Rotas.criarConta),
      actionLabel: 'Confirmar',
      onAction: _code.text.length == 6 ? _confirm : null,
      children: [
        PassoCodigo(
          phone: phone,
          controller: _code,
          error: _error,
          onCompleted: (_) => setState(() => _error = false),
          onResend: () =>
              ref.read(repositorioContaProvider).sendCode(phone).ignore(),
          onChangeNumber: () => context.popOrGo(Rotas.criarConta),
        ),
      ],
    );
  }
}
