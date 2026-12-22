import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/account/telemovel.dart';
import '../../core/widgets/componentes.dart';
import 'rascunho_conta.dart';

/// A04 · Criar perfil, passo 1 de 3: nome e número de telemóvel.
class EcraNomeNumero extends ConsumerStatefulWidget {
  const EcraNomeNumero({super.key});

  @override
  ConsumerState<EcraNomeNumero> createState() => _EstadoNomeNumero();
}

class _EstadoNomeNumero extends ConsumerState<EcraNomeNumero> {
  late final _name = TextEditingController(
    text: ref.read(rascunhoContaProvider).name,
  );
  late final _phone = TextEditingController(
    text: Telemovel.format(ref.read(rascunhoContaProvider).phone ?? ''),
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().length >= 2 && Telemovel.isValid(_phone.text);

  Future<void> _send() async {
    final phone = Telemovel.digits(_phone.text);
    await ref.read(repositorioContaProvider).sendCode(phone);
    ref.read(rascunhoContaProvider.notifier).setNameAndPhone(_name.text, phone);
    if (mounted) context.push(Rotas.criarCodigo).ignore();
  }

  @override
  Widget build(BuildContext context) {
    void changed(String _) => setState(() {});
    return EcraFormulario(
      step: 1,
      title: 'Como te chamas?',
      subtitle: const Text('O teu nome aparece na liga e nas batalhas.'),
      onBack: () => context.popOrGo(Rotas.criarPerfil),
      actionLabel: 'Receber código',
      onAction: _valid ? _send : null,
      children: [
        const SizedBox(height: 22),
        CampoTexto(
          label: 'Nome',
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: changed,
          leading: const Icone(
            Icones.user,
            size: 20,
            color: Cores.onSurfaceVariant,
            strokeWidth: 1.8,
          ),
        ),
        const SizedBox(height: 20),
        CampoTelemovel(
          controller: _phone,
          onChanged: changed,
          onSubmitted: (_) => _valid ? _send() : null,
        ),
      ],
    );
  }
}
