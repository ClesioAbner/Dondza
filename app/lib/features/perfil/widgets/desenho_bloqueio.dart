import 'package:material_ui/material_ui.dart';

import '../../../core/conta/perfil.dart';
import '../../../design/design.dart';
import 'foto_perfil.dart';

/// O desenho de Pessoas bloqueadas: o teu avatar, uns pontos cortados por
/// um ✕ e, do outro lado, outra pessoa a cinzento. Só se vê; o leitor de
/// ecrã não o lê.
class DesenhoBloqueio extends StatelessWidget {
  const DesenhoBloqueio({super.key, required this.perfil});

  /// `null` (sem sessão, nos testes): só a primeira letra.
  final Perfil? perfil;

  static const _altura = 150.0;
  static const _avatar = 84.0;

  /// A outra pessoa: um avatar qualquer, sempre o mesmo.
  static const _outra = EscolhaAvatar(avatar: 'trancas', pele: 3);

  /// Passa as cores a cinzento (a luminância de cada uma).
  static const _cinzento = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 0.55, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final perfil = this.perfil;
    return ExcludeSemantics(
      child: Container(
        height: _altura,
        decoration: BoxDecoration(
          color: cores.menta,
          borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (perfil != null)
              FotoPerfil(perfil: perfil, tamanho: _avatar)
            else
              const SizedBox.square(dimension: _avatar),
            const _Pontos(),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: cores.texto,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icone(Icones.fechar, cor: cores.fundo, tamanho: 18),
              ),
            ),
            const _Pontos(),
            const ColorFiltered(
              colorFilter: _cinzento,
              child: Avatar(
                id: 'outra',
                nome: 'Outra',
                escolha: _outra,
                tamanho: _avatar,
                descricao: '',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dois pontos de cada lado do ✕.
class _Pontos extends StatelessWidget {
  const _Pontos();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          for (var i = 0; i < 2; i++)
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: context.cores.contorno,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
