import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/dondo.dart';
import '../../../core/widgets/widgets.dart';
import 'account_hero.dart';
import 'terms_note.dart';

/// Estrutura do A03 (criar perfil) e do A05 (entrar): topo com o Dondo,
/// título, e em baixo Google, Facebook, número, a pergunta com a ligação
/// para o outro ecrã e os termos.
class WelcomeLayout extends StatelessWidget {
  const WelcomeLayout({
    super.key,
    required this.pose,
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.onGoogle,
    required this.onFacebook,
    required this.phoneLabel,
    required this.onPhone,
    required this.question,
    required this.link,
    required this.onLink,
    this.extra,
  });

  final DondoPose pose;
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;
  final String phoneLabel;
  final VoidCallback onPhone;

  /// Ex.: «Ainda não tens perfil?» + «Criar perfil».
  final String question;
  final String link;
  final VoidCallback onLink;

  /// Por baixo do título (as etiquetas do A03).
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
                  AccountHero(pose: pose, onBack: onBack),
                  const SizedBox(height: 22),
                  _Heading(title: title, subtitle: subtitle),
                  if (extra case final extra?) ...[
                    const SizedBox(height: 33),
                    extra,
                  ],
                  const Spacer(),
                  const SizedBox(height: DzSpacing.xl),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      0,
                      24,
                      bottom > 14 ? bottom + DzSpacing.s : 22,
                    ),
                    child: _Actions(layout: this),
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
class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.subtitle});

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
              style: DzText.headline.copyWith(height: 1.15),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: DzText.body.copyWith(color: DzColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Os três botões, a pergunta com a ligação e os termos.
class _Actions extends StatelessWidget {
  const _Actions({required this.layout});

  final WelcomeLayout layout;

  @override
  Widget build(BuildContext context) {
    final question = DzText.body.copyWith(
      fontSize: 14,
      color: DzColors.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        DzButton(
          label: 'Continuar com Google',
          variant: DzButtonVariant.outlined,
          leading: const BrandIcon(BrandMark.google),
          onPressed: layout.onGoogle,
        ),
        DzButton(
          label: 'Continuar com Facebook',
          variant: DzButtonVariant.outlined,
          leading: const BrandIcon(BrandMark.facebook),
          onPressed: layout.onFacebook,
        ),
        DzButton(
          label: layout.phoneLabel,
          leading: const DzIcon(
            DzIcons.phone,
            size: 20,
            color: DzColors.onPrimary,
          ),
          onPressed: layout.onPhone,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            Text(layout.question, style: question),
            DzLinkButton(
              label: layout.link,
              style: question.copyWith(
                color: DzColors.primary,
                fontWeight: FontWeight.w500,
              ),
              onPressed: layout.onLink,
            ),
          ],
        ),
        const Padding(padding: EdgeInsets.only(top: 2), child: TermsNote()),
      ],
    );
  }
}
