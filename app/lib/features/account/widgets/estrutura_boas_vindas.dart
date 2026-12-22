import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/dondo.dart';
import '../../../core/widgets/componentes.dart';
import 'nota_termos.dart';
import 'topo_conta.dart';

/// Estrutura do A05 (entrar): topo com o Dondo, título, e em baixo
/// Google, Facebook, número e os termos.
class EstruturaBoasVindas extends StatelessWidget {
  const EstruturaBoasVindas({
    super.key,
    required this.pose,
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.onGoogle,
    required this.onFacebook,
    required this.phoneLabel,
    required this.onPhone,
    this.extra,
  });

  final PoseDondo pose;
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final String phoneLabel;
  final VoidCallback onPhone;

  /// Por baixo do título (ex.: as etiquetas «Sequência», «Liga», «Amigos»).
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TopoConta(pose: pose, onBack: onBack),
                  const SizedBox(height: 22),
                  _Titulos(title: title, subtitle: subtitle),
                  if (extra case final extra?) ...[
                    const SizedBox(height: 33),
                    extra,
                  ],
                  const Spacer(),
                  const SizedBox(height: Espacos.xl),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      0,
                      24,
                      bottom > 14 ? bottom + Espacos.s : 22,
                    ),
                    child: _Acoes(layout: this),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Título 28/600 e o texto 15 por baixo, ao centro.
class _Titulos extends StatelessWidget {
  const _Titulos({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: Tipografia.headline.copyWith(height: 1.15),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Tipografia.body.copyWith(color: Cores.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Os três botões e os termos.
class _Acoes extends StatelessWidget {
  const _Acoes({required this.layout});

  final EstruturaBoasVindas layout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Botao(
          label: 'Continuar com Google',
          variant: TipoBotao.outlined,
          leading: const IconeMarca(Marca.google),
          onPressed: layout.onGoogle,
        ),
        Botao(
          label: 'Continuar com Facebook',
          variant: TipoBotao.outlined,
          leading: const IconeMarca(Marca.facebook),
          onPressed: layout.onFacebook,
        ),
        Botao(
          label: layout.phoneLabel,
          leading: const Icone(Icones.phone, size: 20, color: Cores.onPrimary),
          onPressed: layout.onPhone,
        ),
        const Padding(padding: EdgeInsets.only(top: 6), child: NotaTermos()),
      ],
    );
  }
}
