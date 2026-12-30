import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/conta/controlador_conta.dart';
import '../../core/conta/email.dart';
import '../../core/conta/forma_entrada.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../design/design.dart';
import 'codigo_screen.dart';

/// Antes de apagar a conta, a pessoa entra outra vez, da forma com que
/// entrou: o Google ou o Facebook pedem a conta de novo; o e-mail recebe
/// um código, escrito numa folha.
///
/// `true` se é a mesma pessoa; `false` se desistiu ou escolheu outra
/// conta. Sem rede, lança (quem chama avisa e não apaga).
Future<bool> entrarOutraVez(BuildContext context, WidgetRef ref) async {
  final perfil = ref.read(contaProvider).perfil;
  if (perfil == null) return false;
  final repositorio = ref.read(repositorioContaProvider);
  final email = perfil.email;
  final forma =
      perfil.entrada ??
      (email == null ? FormaEntrada.google : FormaEntrada.email);
  switch (forma) {
    case FormaEntrada.google || FormaEntrada.facebook:
      final rede = RedeSocial.values.byName(forma.name);
      final outra = await repositorio.perfilDaRede(rede);
      final mesma =
          email == null ||
          outra.email == null ||
          Email.limpo(outra.email!) == Email.limpo(email);
      if (!mesma && context.mounted) {
        avisarFalha(context, 'Essa não é a conta com que entraste.');
      }
      return mesma;
    case FormaEntrada.email:
      if (email == null) return false;
      await repositorio.enviarCodigo(email);
      if (!context.mounted) return false;
      final certo = await abrirFolha<bool>(
        context,
        titulo: 'Confirma que és tu',
        conteudo: (_) => _FolhaCodigo(email),
      );
      return certo ?? false;
  }
}

/// O código de 6 números, como no `4-codigo`: ao sexto número confirma
/// sozinho; errado, as casas ficam vermelhas.
class _FolhaCodigo extends ConsumerStatefulWidget {
  const _FolhaCodigo(this.email);

  final String email;

  @override
  ConsumerState<_FolhaCodigo> createState() => _EstadoFolhaCodigo();
}

class _EstadoFolhaCodigo extends ConsumerState<_FolhaCodigo> {
  final _codigo = TextEditingController();
  bool _errado = false;
  bool _semRede = false;
  bool _aConfirmar = false;

  @override
  void initState() {
    super.initState();
    _codigo.addListener(() {
      if ((_errado || _semRede) && _codigo.text.length < EcraCodigo.casas) {
        setState(() => _errado = _semRede = false);
      }
    });
  }

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _confirmar(String codigo) async {
    if (_aConfirmar) return;
    setState(() => _aConfirmar = true);
    final bool certo;
    try {
      certo = await ref
          .read(repositorioContaProvider)
          .confirmarCodigo(widget.email, codigo);
    } on Object {
      if (mounted) {
        setState(() {
          _aConfirmar = false;
          _semRede = true;
        });
      }
      return;
    }
    if (!mounted) return;
    if (certo) {
      context.pop(true);
      return;
    }
    setState(() {
      _aConfirmar = false;
      _errado = true;
    });
    _codigo.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _codigo.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Para apagar a conta, escreve o código que mandámos para '
            '${Email.escondido(widget.email)}.',
            style: context.letra.corpo.copyWith(fontSize: 16, height: 1.45),
          ),
          const SizedBox(height: 18),
          CampoCodigo(
            controller: _codigo,
            casas: EcraCodigo.casas,
            errado: _errado,
            onCompleto: _confirmar,
          ),
          if (_errado) const AvisoErro(EcraCodigo.avisoErrado),
          if (_semRede) const AvisoErro(AvisoErro.semInternet),
        ],
      ),
    );
  }
}
