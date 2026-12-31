import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../avatares.dart';
import '../cores.dart';
import '../cores_tema.dart';
import '../letra.dart';
import 'imagem.dart';

/// A cara redonda de uma pessoa (design → 8.1 Avatares). Por ordem: a
/// fotografia que ela escolheu, a de exemplo, o avatar desenhado ([escolha])
/// ou, se ainda não escolheu, a primeira letra do [nome], com a cor tirada
/// do [id]: sempre a mesma, em todos os ecrãs e em todos os telemóveis.
///
/// O desenho é quadrado: é aqui que se corta em círculo. O anel por fora é
/// o `box-shadow` dos desenhos: não ocupa espaço.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.id,
    required this.nome,
    required this.tamanho,
    this.escolha,
    this.foto,
    this.ficheiro,
    this.anel = 0,
    this.corAnel = CorExtra.branco,
    this.descricao = 'Fotografia de perfil',
    this.redondo = true,
  });

  /// Fundo e letra de quem ainda não escolheu avatar.
  static const coresLetra = [
    (Color(0xFFD3E8D8), Color(0xFF1F4632)),
    (Color(0xFFFBDDCB), Color(0xFF8A3409)),
    (Color(0xFFE6E3D6), Color(0xFF4A4327)),
    (Color(0xFF336A4C), Color(0xFFFFFFFF)),
    (Color(0xFFDDE4DC), Color(0xFF1F2A22)),
    (Color(0xFFF3C9AE), Color(0xFF7A2E08)),
  ];

  /// As cores da letra de quem tem este [id]. Uma soma simples dos
  /// caracteres (e não o `hashCode`, que pode mudar entre versões do Dart).
  static (Color, Color) coresDe(String id) {
    var soma = 0;
    for (final unidade in id.codeUnits) {
      soma = (soma * 31 + unidade) & 0x7fffffff;
    }
    return coresLetra[soma % coresLetra.length];
  }

  /// A primeira letra do nome, em maiúscula («?» sem nome).
  static String letraDe(String nome) {
    final limpo = nome.trim();
    return limpo.isEmpty ? '?' : limpo.characters.first.toUpperCase();
  }

  /// O identificador estável da pessoa (escolhe a cor da letra).
  final String id;

  /// O nome, para a letra.
  final String nome;
  final double tamanho;

  /// O avatar desenhado; `null` se ainda não escolheu.
  final EscolhaAvatar? escolha;

  /// Fotografia de exemplo, em `assets/img/<foto>.jpg`.
  final String? foto;

  /// Fotografia escolhida pela pessoa, guardada no telemóvel. Tem prioridade
  /// sobre tudo o resto.
  final String? ficheiro;

  final double anel;
  final Color corAnel;

  /// O que o leitor de ecrã diz.
  final String descricao;

  /// Redondo (o normal) ou quadrado (a fotografia presa no caderno do
  /// Encontrámos).
  final bool redondo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: descricao,
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          shape: redondo ? BoxShape.circle : BoxShape.rectangle,
          color: coresDe(id).$1,
          boxShadow: anel > 0
              ? [BoxShadow(color: corAnel, spreadRadius: anel)]
              : null,
        ),
        clipBehavior: redondo ? Clip.antiAlias : Clip.hardEdge,
        child: ExcludeSemantics(child: _imagem(context)),
      ),
    );
  }

  Widget _imagem(BuildContext context) {
    final semFoto = switch (escolha) {
      final escolha? => DesenhoDoAvatar(
        escolha,
        tamanho: tamanho,
        enquantoLe: _letra(),
      ),
      null => _letra(),
    };
    final cache = (tamanho * MediaQuery.devicePixelRatioOf(context)).ceil();
    if (ficheiro case final caminho?) {
      return Image.file(
        File(caminho),
        fit: BoxFit.cover,
        cacheWidth: cache,
        // A fotografia pode ter sido apagada: fica o avatar.
        errorBuilder: (_, _, _) => semFoto,
      );
    }
    if (foto case final exemplo?) {
      return Image.asset(
        Imagem.caminho('$exemplo.jpg'),
        fit: BoxFit.cover,
        cacheWidth: cache,
      );
    }
    return semFoto;
  }

  /// A letra: 42% do círculo.
  Widget _letra() => Center(
    child: Text(
      letraDe(nome),
      style: TextStyle(
        fontFamily: Letra.familia,
        fontSize: tamanho * 0.42,
        fontWeight: FontWeight.w800,
        height: 1,
        color: coresDe(id).$2,
      ),
    ),
  );
}

/// Um avatar desenhado, quadrado, com as cores de [escolha] (o Perfil, o
/// ecrã de escolher). No escuro, o fundo é o do tema para todos; as cores
/// da pessoa nunca mudam. Enquanto o SVG é lido, mostra [enquantoLe].
class DesenhoDoAvatar extends StatefulWidget {
  const DesenhoDoAvatar(
    this.escolha, {
    super.key,
    required this.tamanho,
    this.enquantoLe = const SizedBox.shrink(),
  });

  final EscolhaAvatar escolha;
  final double tamanho;
  final Widget enquantoLe;

  @override
  State<DesenhoDoAvatar> createState() => _EstadoDesenho();
}

class _EstadoDesenho extends State<DesenhoDoAvatar> {
  /// O desenho à vista: fica por baixo do novo enquanto este se prepara,
  /// para trocar de avatar, pele ou fundo não piscar em branco.
  String? _anterior;
  String? _actual;
  Future<String?>? _aLer;

  /// O fundo do tema (no escuro); `null`: o da escolha.
  Color? _fundoTema;
  var _primeira = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final fundo = context.cores.fundoAvatar;
    if (_primeira || fundo != _fundoTema) {
      _primeira = false;
      _fundoTema = fundo;
      _escolher();
    }
  }

  @override
  void didUpdateWidget(DesenhoDoAvatar antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.escolha != widget.escolha) _escolher();
  }

  /// Já lido ([CatalogoAvatares.preparar]): desenha logo. Senão, lê.
  void _escolher() {
    final fundoTema = _fundoTema;
    final pronto = CatalogoAvatares.lido?.svgJa(
      widget.escolha,
      fundoTema: fundoTema,
    );
    if (pronto != null) {
      _mostrar(pronto);
      return;
    }
    final escolha = widget.escolha;
    final leitura = _aLer = _ler(escolha, fundoTema);
    leitura.then((svg) {
      if (!mounted || svg == null || leitura != _aLer) return;
      setState(() => _mostrar(svg));
    });
  }

  void _mostrar(String svg) {
    if (svg == _actual) return;
    _anterior = _actual;
    _actual = svg;
    _aLer = null;
  }

  Future<String?> _ler(EscolhaAvatar escolha, Color? fundoTema) async {
    // Sem dependência: também serve no initState.
    final bundle =
        context.getInheritedWidgetOfExactType<DefaultAssetBundle>()?.bundle ??
        rootBundle;
    final catalogo = await CatalogoAvatares.ler(bundle);
    return catalogo.svg(escolha, fundoTema: fundoTema, bundle: bundle);
  }

  Widget _desenho(String svg) => SvgPicture.string(
    svg,
    width: widget.tamanho,
    height: widget.tamanho,
    fit: BoxFit.cover,
  );

  @override
  Widget build(BuildContext context) {
    final actual = _actual;
    if (actual == null) return widget.enquantoLe;
    final anterior = _anterior;
    return Stack(
      alignment: Alignment.center,
      children: [if (anterior != null) _desenho(anterior), _desenho(actual)],
    );
  }
}
