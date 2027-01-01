/// Ícones de traço do design novo: os mesmos `<path>` dos HTML (grelha de
/// 24, traço 2, pontas redondas), desenhados com flutter_svg.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Os traços (`d` do `<path>`) de cada ícone.
abstract final class Icones {
  static const inicio = 'M4 11l8-7 8 7v9h-5v-6H9v6H4z';
  static const estudar = 'M6 3h8l4 4v14H6zM14 3v4h4M9 12h6M9 16h6';
  static const jogar = 'M8 5l11 7-11 7z';

  /// Dois lápis cruzados, como o separador Jogar (Desafios dos amigos).
  static const desafio =
      'M3.5 20.5l1.2-4.7L16.6 3.9a1.7 1.7 0 0 1 2.4 0l1.1 1.1a1.7 1.7 0 0 1 '
      '0 2.4L8.2 19.3zM20.5 20.5l-1.2-4.7L7.4 3.9a1.7 1.7 0 0 0-2.4 0l-1.1 '
      '1.1a1.7 1.7 0 0 0 0 2.4L15.8 19.3z';
  static const progresso = 'M5 20V11M12 20V4M19 20v-6';
  static const perfil =
      'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0';
  static const chama =
      'M12 3c1 4 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-5 1-9z';
  static const mais = 'M12 5v14M5 12h14';

  /// O − da Nova sessão.
  static const menos = 'M5 12h14';

  /// A seta para cima de «Enviar PDF ou Word» (Estudar).
  static const subir = 'M12 19V5M6 11l6-6 6 6';
  static const outraVez =
      'M20 11a8 8 0 0 0-14.9-3M4 13a8 8 0 0 0 14.9 3M5 3v5h5M19 21v-5h-5';
  static const fechar = 'M6 6l12 12M18 6L6 18';
  static const certo = 'M5 12.5l4.5 4.5L19 7';
  static const voltar = 'M15 5l-7 7 7 7';
  static const seguinte = 'M9 5l7 7-7 7';
  static const estrela =
      'M12 3l2.7 5.6 6.1.8-4.5 4.3 1.1 6.1L12 16.9l-5.4 2.9 1.1-6.1L3.2 9.4l6.1-.8z';

  /// Um círculo com «!» (os avisos de erro da conta).
  static const aviso =
      'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7.5v5M12 16.5h.01';

  /// O olho da password: [verPassword] mostra-a, [esconderPassword] (o olho
  /// riscado) esconde-a.
  static const verPassword =
      'M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z';
  static const esconderPassword =
      'M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12zM12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM4 4l16 16';

  /// Dois quadrados, um por cima do outro (copiar o código da sala).
  static const copiar =
      'M10 8h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2z'
      'M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2';
  static const relogio = 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7v5l3 2';
  static const pessoas =
      'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21a7 7 0 0 1 14 0M16 3.5a4 4 0 0 1 0 7.5M18 14a6 6 0 0 1 4 7';
  static const cadeado = 'M7 11V8a5 5 0 0 1 10 0v3M5 11h14v10H5z';
  static const bandeira = 'M5 21V4h12l-2 4 2 4H5';
  static const sino = 'M6 17v-6a6 6 0 0 1 12 0v6l2 2H4zM10 21h4';
  static const enviar = 'M12 16V4M7 9l5-5 5 5M5 20h14';
  static const alvo =
      'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 12h.01';
  static const lampada =
      'M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10.5c.7.7 1 1.5 1 2.5h6c0-1 .3-1.8 1-2.5A6 6 0 0 0 12 3z';

  /// O globo da capa do passaporte (Volta ao mundo).
  static const globo =
      'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM3 12h18M12 3c2.5 2.5 3.8 5.5 '
      '3.8 9s-1.3 6.5-3.8 9c-2.5-2.5-3.8-5.5-3.8-9S9.5 5.5 12 3z';
  static const trofeu =
      'M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0zM7 6H4a3 3 0 0 0 3 4M17 6h3a3 3 0 0 1-3 4';

  /// Um ponto de interrogação num círculo (Ajuda no Perfil).
  static const ajuda =
      'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM9.5 9.5a2.5 2.5 0 1 1 3.5 '
      '2.3c-.6.3-1 .9-1 1.6v.6M12 17h.01';
  static const relatorio = 'M6 3h8l4 4v14H6zM14 3v4h4M9 12h6M9 16h6';

  /// Dois cursores (as Definições na lista do Perfil).
  static const ajustes =
      'M4 8h9M19 8h1M4 16h1M11 16h9M16 10a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM8 18a2 2 0 1 0 0-4 2 2 0 0 0 0 4z';

  /// Um envelope (Continuar com email).
  /// Uma chave: «Mudar a password».
  static const chave =
      'M15 13a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12.2 11.8L4 20M7 17l2 2M9.5 14.5l2 2';

  static const email = 'M3 6h18v12H3zM3 7l9 6 9-6';

  /// A seta para baixo, sobre uma linha (pedir uma cópia dos dados).
  static const descarregar = 'M12 4v11M7 10l5 5 5-5M5 20h14';

  /// A porta com a seta para fora (terminar sessão).
  static const sair = 'M10 4H5v16h5M15 8l4 4-4 4M19 12H9';

  /// Uma folha com o canto dobrado (os documentos).
  static const documento = 'M6 3h8l4 4v14H6zM14 3v4h4';

  /// O caixote do lixo (apaga e desaparece).
  static const lixo = 'M4 7h16M10 11v6M14 11v6M6 7l1 13h10l1-13M9 7V4h6v3';
  static const definicoes =
      'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6zM12 3v3M12 18v3M3 12h3M18 12h3M5.6 5.6l2 2M16.4 16.4l2 2M5.6 18.4l2-2M16.4 7.6l2-2';
}

/// Um ícone de [Icones] com a cor e o tamanho dados. É decorativo: quem o
/// usa dá o texto ao leitor de ecrã.
class Icone extends StatelessWidget {
  const Icone(
    this.traco, {
    super.key,
    required this.cor,
    this.tamanho = 24,
    this.espessura = 2,
    this.cheio = false,
  });

  final String traco;
  final Color cor;
  final double tamanho;

  /// O `stroke-width` (2 em quase todos; 3 no visto das escolhas).
  final double espessura;

  /// Pintado por dentro em vez de só o traço (a ★ do exame no Caminho).
  final bool cheio;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.string(_svg, width: tamanho, height: tamanho),
    );
  }

  String get _svg {
    final hex = cor.toARGB32().toRadixString(16).padLeft(8, '0');
    final rgb = '#${hex.substring(2)}';
    final opacidade = cor.a;
    return '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
        '<path d="$traco" ${cheio ? 'fill="$rgb" fill-opacity="$opacidade"' : 'fill="none"'} '
        'stroke="$rgb" stroke-opacity="$opacidade" '
        'stroke-width="$espessura" stroke-linecap="round" stroke-linejoin="round"/>'
        '</svg>';
  }
}
