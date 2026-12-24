import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/account/telemovel.dart';
import '../../design/design.dart';
import 'rascunho_conta.dart';

/// Numero: o número de telemóvel. «Enviar código» só acende com um número
/// de Moçambique válido (9 algarismos, 82–87).
class EcraNumero extends ConsumerStatefulWidget {
  const EcraNumero({super.key});

  @override
  ConsumerState<EcraNumero> createState() => _EstadoNumero();
}

class _EstadoNumero extends ConsumerState<EcraNumero> {
  final _numero = TextEditingController();
  bool _aEnviar = false;

  @override
  void dispose() {
    _numero.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() => _aEnviar = true);
    final digitos = Telemovel.digits(_numero.text);
    try {
      await ref.read(repositorioContaProvider).sendCode(digitos);
    } on Object {
      // Sem rede ou o servidor falhou: o botão volta e a pessoa tenta outra vez.
      if (mounted) {
        setState(() => _aEnviar = false);
        avisarFalha(
          context,
          'Não foi possível enviar o código. Tenta outra vez.',
        );
      }
      return;
    }
    ref.read(rascunhoContaProvider.notifier).comNumero(digitos);
    if (!mounted) return;
    setState(() => _aEnviar = false);
    context.push(Rotas.codigo).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final valido = Telemovel.isValid(_numero.text);
    return EcraPasso(
      onVoltar: () => context.popOrGo(Rotas.login),
      filhos: [
        const SizedBox(height: 8),
        const TituloEcra('Qual é o teu número?'),
        const SizedBox(height: 10),
        const SubtituloEcra('Enviamos um código por SMS.'),
        const SizedBox(height: 28),
        CampoTelefone(
          controller: _numero,
          onChanged: (_) => setState(() {}),
        ).entrar(context, atraso: const Duration(milliseconds: 150)),
        const Spacer(),
      ],
      rodape: Botao(
        'Enviar código',
        relevo: true,
        onTap: valido && !_aEnviar ? _enviar : null,
      ),
    );
  }
}
