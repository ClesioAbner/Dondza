import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/duelo.dart';

/// A última batalha em grande (`actualizacao-fluxo → 6-jogar`): o teu
/// número à esquerda, o do adversário à direita e o Dondo no meio. Ganhou
/// quem tem o número verde; o outro fica apagado.
///
/// Sem batalhas ainda, 0 a 0 com o Dondo a acenar.
class UltimaBatalha extends StatelessWidget {
  const UltimaBatalha({super.key, required this.batalha, required this.onTap});

  /// `null`: ainda nenhuma batalha.
  final BatalhaPassada? batalha;

  /// Abre as batalhas (as últimas e a escolha da disciplina).
  final VoidCallback onTap;

  static const altura = 232.0;

  /// O Dondo do meio.
  static const _dondo = 226.0;

  /// Os números: 178 de letra, a encolher se não couberem (10 ou mais).
  static const _numero = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 178,
    fontWeight: FontWeight.w800,
    height: 1,
    letterSpacing: -10,
  );

  static const _nome = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    letterSpacing: -0.4,
  );

  /// Para o leitor de ecrã.
  String get _rotulo {
    final b = batalha;
    if (b == null) return 'Ainda sem batalhas. Ver as batalhas';
    final como = switch (b.resultado) {
      ResultadoDuelo.vitoria => 'ganhaste',
      ResultadoDuelo.derrota => 'perdeste',
      ResultadoDuelo.empate => 'empataram',
    };
    return 'Última batalha, contra ${b.adversario.nome}: $como, '
        '${b.tu} a ${b.outro}. Ver as batalhas';
  }

  @override
  Widget build(BuildContext context) {
    final b = batalha;
    final tu = b?.tu ?? 0;
    final outro = b?.outro ?? 0;
    // Num empate os dois ficam verdes; em 0 a 0, os dois apagados.
    Color cor(int este, int aquele) => b == null
        ? CorExtra.placarApagado
        : este >= aquele
        ? Cor.verde
        : CorExtra.placarApagado;
    final (estado, pose) = switch (b?.resultado) {
      null => (EstadoDondo.recebe, PoseDondo.ola),
      ResultadoDuelo.vitoria => (EstadoDondo.festeja, PoseDondo.festa),
      ResultadoDuelo.derrota => (EstadoDondo.anima, PoseDondo.ups),
      ResultadoDuelo.empate => (EstadoDondo.espera, PoseDondo.boa),
    };
    return Tocavel(
      onTap: onTap,
      rotulo: _rotulo,
      child: SizedBox(
        height: altura,
        child: LayoutBuilder(
          builder: (context, limites) {
            final lado = limites.maxWidth * 0.36;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  width: lado,
                  child: _Numero('$tu', cor(tu, outro), Alignment.centerLeft),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  width: lado,
                  child: _Numero(
                    '$outro',
                    cor(outro, tu),
                    Alignment.centerRight,
                  ),
                ),
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: Text('Tu', style: _nome.copyWith(color: Cor.texto)),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: lado,
                  child: Text(
                    b?.adversario.nome ?? 'Adversário',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _nome.copyWith(color: Cor.textoSecundario),
                  ),
                ),
                Positioned(
                  left: (limites.maxWidth - _dondo) / 2,
                  top: -6,
                  child: IgnorePointer(
                    child: DondoReaccao(estado, pose: pose, tamanho: _dondo),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.texto, this.cor, this.alinhamento);

  final String texto;
  final Color cor;
  final Alignment alinhamento;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 178,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alinhamento,
        child: Text(
          texto,
          textScaler: TextScaler.noScaling,
          style: UltimaBatalha._numero.copyWith(color: cor),
        ),
      ),
    );
  }
}

/// O texto do botão por baixo: «Desforra», como no fim de uma batalha, ou
/// a primeira batalha.
String textoDesforra(BatalhaPassada? batalha) =>
    batalha == null ? 'Primeira batalha' : 'Desforra';
