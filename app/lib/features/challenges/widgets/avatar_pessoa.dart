import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/account/controlador_conta.dart';
import '../../../core/imagens.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/pessoa.dart';

/// Foto redonda de um adversário (ou a inicial), com um anel opcional à
/// volta (K02, K03) e a bolinha verde de quem está online (K07).
class AvatarPessoa extends StatelessWidget {
  const AvatarPessoa(
    this.person, {
    super.key,
    this.size = 44,
    this.ring,
    this.ringWidth = 3,
    this.showOnline = false,
  });

  final Pessoa person;
  final double size;
  final Color? ring;
  final double ringWidth;

  /// Mostra a bolinha de 12 dp se a pessoa estiver online.
  final bool showOnline;

  @override
  Widget build(BuildContext context) {
    final avatar = _ComAnel(
      ring: ring,
      width: ringWidth,
      child: Avatar(
        size: size,
        initials: person.initial,
        photo: switch (person.photo) {
          final photo? => Imagens.photo(photo),
          null => null,
        },
        initialsSize: initialsFor(size),
      ),
    );
    if (!showOnline || !person.online) return avatar;
    return Stack(
      children: [
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Cores.primary,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Cores.surface, spreadRadius: 2)],
            ),
          ),
        ),
      ],
    );
  }

  /// Iniciais a 40 % do círculo (44 → 18, 40 → 16, 36 → 14, 32 → 13).
  static double initialsFor(double size) => (size * 0.4).roundToDouble();
}

/// A própria pessoa: a foto do perfil (ou as iniciais; «EU» no convidado).
class AvatarEu extends ConsumerWidget {
  const AvatarEu({super.key, this.size = 44, this.ring, this.ringWidth = 3});

  final double size;
  final Color? ring;
  final double ringWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(contaProvider.select((a) => a.profile));
    return _ComAnel(
      ring: ring,
      width: ringWidth,
      child: Avatar(
        size: size,
        initials: profile?.initials ?? 'EU',
        photo: switch (profile?.photo) {
          final photo? => Imagens.photo(photo),
          null => null,
        },
        initialsSize: AvatarPessoa.initialsFor(size) * 0.8,
      ),
    );
  }
}

/// O primeiro nome da própria pessoa («Convidado» sem perfil, como na Liga).
String nomeEu(WidgetRef ref) =>
    ref.watch(contaProvider.select((a) => a.profile?.firstName)) ?? 'Convidado';

/// Anel à volta do círculo (o `box-shadow: 0 0 0 Npx` dos HTML).
class _ComAnel extends StatelessWidget {
  const _ComAnel({required this.child, this.ring, this.width = 3});

  final Widget child;
  final Color? ring;
  final double width;

  @override
  Widget build(BuildContext context) {
    final ring = this.ring;
    if (ring == null) return child;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: ring, spreadRadius: width)],
      ),
      child: child,
    );
  }
}
