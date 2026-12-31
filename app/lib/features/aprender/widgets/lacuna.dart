import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/aula.dart';
import '../domain/tentativa.dart';

/// O sítio da resposta no desenho: um «?» laranja enquanto falta; depois,
/// a opção tocada, a verde se é a certa ou a vermelho se não é. Num fundo
/// escuro, as versões claras das mesmas cores.
class Lacuna {
  const Lacuna({
    this.resposta,
    this.certa = false,
    this.escuro = false,
    this.tema = CoresDondza.claro,
  });

  factory Lacuna.de(
    Tentativa tentativa, {
    required bool escuro,
    required CoresDondza tema,
  }) => Lacuna(
    resposta: tentativa.resposta,
    certa: tentativa.acertou,
    escuro: escuro,
    tema: tema,
  );

  final String? resposta;
  final bool certa;
  final bool escuro;

  /// O tema da app, para as cores sobre o cartão claro (que no tema escuro
  /// também fica escuro).
  final CoresDondza tema;

  String get texto => resposta ?? '?';

  Color get cor => switch ((resposta, certa, escuro)) {
    (null, _, _) => Cor.laranja,
    (_, true, false) => tema.verdeCheio,
    (_, true, true) => CorExtra.certoNoite,
    (_, false, false) => tema.erro,
    (_, false, true) => CoresDondza.claro.perigoFundo,
  };

  /// A cor do texto à volta.
  Color get tinta => escuro ? CorExtra.branco : tema.texto;

  /// O [texto] da pergunta com a lacuna no sítio do `{r}`.
  List<InlineSpan> partes(String texto) {
    final pedacos = texto.split(Aquecimento.marca);
    return [
      for (var i = 0; i < pedacos.length; i++) ...[
        if (i > 0)
          TextSpan(
            text: this.texto,
            style: TextStyle(color: cor),
          ),
        TextSpan(text: pedacos[i]),
      ],
    ];
  }

  /// O que o leitor de ecrã lê no sítio da resposta.
  String lido(String texto) =>
      texto.replaceAll(Aquecimento.marca, resposta ?? 'qual?');
}

/// Põe o desenho na largura toda e, se não cabe na altura (ecrã pequeno,
/// letra grande), encolhe-o por inteiro.
class Encaixar extends StatelessWidget {
  const Encaixar({
    super.key,
    required this.child,
    this.alinhamento = Alignment.center,
  });

  final Widget child;
  final Alignment alinhamento;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alinhamento,
        child: SizedBox(width: limites.maxWidth, child: child),
      ),
    );
  }
}
