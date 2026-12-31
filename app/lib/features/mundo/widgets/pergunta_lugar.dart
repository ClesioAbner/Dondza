import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../progresso/data/repositorio_mapa.dart';
import '../../progresso/domain/mapa_mocambique.dart';
import '../../progresso/widgets/relevo_provincias.dart';
import '../domain/lugar.dart';
import '../domain/sessao_lugar.dart';

/// O corpo de uma pergunta de um lugar (`3-pergunta-…`): o título e, pelo
/// `tipo`, a fotografia com as respostas, as quatro fotografias, as duas
/// a comparar, o mapa ou as bandeiras. As imagens enchem o espaço até ao
/// botão; num ecrã pequeno (ou com a letra grande) encolhem elas, nunca o
/// texto, e o resto desliza.
class CorpoPerguntaLugar extends StatelessWidget {
  const CorpoPerguntaLugar({
    super.key,
    required this.sessao,
    required this.onEscolher,
    required this.onProvincia,
    this.dica,
  });

  final SessaoLugar sessao;
  final ValueChanged<int> onEscolher;
  final ValueChanged<String> onProvincia;

  /// O Dondo com a dica, por baixo das respostas, quando foi pedida.
  final Widget? dica;

  /// Abaixo disto (ou com a letra grande), as imagens têm altura fixa e o
  /// corpo desliza.
  static const _alturaMinima = 520.0;
  static const _imagemFixa = 170.0;

  @override
  Widget build(BuildContext context) {
    final pergunta = sessao.atual;
    final letraGrande = MediaQuery.textScalerOf(context).scale(10) > 13;
    return LayoutBuilder(
      builder: (context, limites) {
        final apertado = letraGrande || limites.maxHeight < _alturaMinima;
        final partes = _partes(context, pergunta, apertado: apertado);
        final titulo = Semantics(
          header: true,
          child: Text(
            pergunta.pergunta,
            style: context.letra.pergunta.copyWith(
              fontSize: 26,
              letterSpacing: -0.8,
            ),
          ),
        );
        if (apertado) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Margem.ecra,
              12,
              Margem.ecra,
              16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                titulo,
                const SizedBox(height: 14),
                for (final parte in partes) parte.widget,
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 12, Margem.ecra, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              titulo,
              const SizedBox(height: 14),
              for (final parte in partes)
                if (parte.enche)
                  Expanded(child: parte.widget)
                else
                  parte.widget,
            ],
          ),
        );
      },
    );
  }

  /// As peças do corpo; as que [enche] ficam com o espaço que sobra.
  List<({Widget widget, bool enche})> _partes(
    BuildContext context,
    PerguntaLugar pergunta, {
    required bool apertado,
  }) {
    Widget imagem(ImagemPergunta foto) {
      final widget = FotoPergunta(
        foto,
        revelada: sessao.verificada && sessao.certa
            ? pergunta.imagemCerta
            : null,
        rotulo: pergunta.tipo == TipoPerguntaLugar.perto
            // Nas `perto`, o nome do lugar não se diz.
            ? 'Um bocado de uma fotografia'
            : 'Fotografia de ${sessao.lugar.nome}',
      );
      return apertado ? SizedBox(height: _imagemFixa, child: widget) : widget;
    }

    final dica = this.dica;
    final comDica = [if (dica != null) (widget: dica, enche: false)];
    final onEscolher = sessao.verificada ? null : this.onEscolher;

    switch (pergunta.tipo) {
      case TipoPerguntaLugar.perto || TipoPerguntaLugar.facto:
        return [
          if (pergunta.imagem case final foto?)
            (widget: imagem(foto), enche: true),
          (
            widget: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Respostas(
                opcoes: pergunta.opcoes,
                estados: _estados(pergunta.opcoes.length),
                onEscolher: onEscolher,
              ),
            ),
            enche: false,
          ),
          ...comDica,
        ];
      case TipoPerguntaLugar.bandeira:
        return [
          if (pergunta.imagem case final foto?)
            (widget: imagem(foto), enche: true),
          (
            widget: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: _Grelha(
                altura: apertado ? 130 : 150,
                filhos: [
                  for (final (i, b) in pergunta.bandeiras.indexed)
                    _CartaoBandeira(
                      codigo: b.codigo,
                      pais: b.pais,
                      estado: _estado(i),
                      onTap: onEscolher == null ? null : () => onEscolher(i),
                    ),
                ],
              ),
            ),
            enche: false,
          ),
          ...comDica,
        ];
      case TipoPerguntaLugar.escolhe:
        final grelha = _Grelha(
          altura: apertado ? _imagemFixa : null,
          filhos: [
            for (final (i, foto) in pergunta.imagens.indexed)
              _FotoResposta(
                foto: foto,
                letra: PerguntaLugar.letra(i),
                estado: _estado(i),
                onTap: onEscolher == null ? null : () => onEscolher(i),
              ),
          ],
        );
        return [(widget: grelha, enche: true), ...comDica];
      case TipoPerguntaLugar.compara:
        return [
          for (final (i, foto) in pergunta.imagens.indexed) ...[
            if (i > 0) (widget: const SizedBox(height: 14), enche: false),
            (
              widget: _FotoResposta(
                foto: foto,
                letra: PerguntaLugar.letra(i),
                nome: foto.nome,
                estado: _estado(i),
                altura: apertado ? _imagemFixa : null,
                onTap: onEscolher == null ? null : () => onEscolher(i),
              ),
              enche: !apertado,
            ),
          ],
          ...comDica,
        ];
      case TipoPerguntaLugar.mapa:
        return [
          (
            widget: Row(
              children: [
                if (pergunta.imagem case final foto?)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 92,
                      height: 66,
                      child: FotoPergunta(foto, raio: 0, rotulo: null),
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Toca na província.',
                    style: context.letra.corpo.copyWith(
                      color: context.cores.textoSecundario,
                    ),
                  ),
                ),
              ],
            ),
            enche: false,
          ),
          (
            widget: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: apertado
                  ? SizedBox(
                      height: 360,
                      child: _MapaPergunta(sessao, onProvincia: onProvincia),
                    )
                  : _MapaPergunta(sessao, onProvincia: onProvincia),
            ),
            enche: !apertado,
          ),
          ...comDica,
        ];
    }
  }

  EstadoOpcao _estado(int i) {
    if (!sessao.verificada) {
      return i == sessao.escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
    }
    if (i == sessao.atual.certa) return EstadoOpcao.certa;
    if (i == sessao.escolhida) return EstadoOpcao.errada;
    return EstadoOpcao.normal;
  }

  List<EstadoOpcao> _estados(int quantas) => [
    for (var i = 0; i < quantas; i++) _estado(i),
  ];
}

/// Uma fotografia de uma pergunta, inteira, a encher o espaço (só se
/// corta, nunca se amplia), à volta de `x` e `y`. Com [revelada] (acertou
/// numa `perto`), passa em 400 ms para a fotografia do lugar; sem
/// movimento, logo.
class FotoPergunta extends StatelessWidget {
  const FotoPergunta(
    this.foto, {
    super.key,
    this.revelada,
    this.raio = Raio.lista,
    required this.rotulo,
  });

  final ImagemPergunta foto;
  final ImagemPergunta? revelada;
  final double raio;

  /// O que o leitor de ecrã diz; `null`, a imagem é decorativa.
  final String? rotulo;

  static const _passar = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final mostrada = revelada ?? foto;
    final centro = Alignment(mostrada.x / 50 - 1, mostrada.y / 50 - 1);
    final imagem = ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: AnimatedSwitcher(
        duration: context.semMovimento ? Duration.zero : _passar,
        layoutBuilder: (actual, anteriores) =>
            Stack(fit: StackFit.expand, children: [...anteriores, ?actual]),
        child: SizedBox.expand(
          key: ValueKey(mostrada.ficheiro),
          child: Imagem(
            mostrada.foto,
            ajuste: BoxFit.cover,
            alinhamento: centro,
          ),
        ),
      ),
    );
    final rotulo = this.rotulo;
    return rotulo == null
        ? imagem
        : Semantics(image: true, label: rotulo, child: imagem);
  }
}

/// Duas colunas: quatro peças em duas linhas. Sem [altura], as linhas
/// dividem o espaço que houver.
class _Grelha extends StatelessWidget {
  const _Grelha({required this.filhos, this.altura});

  final List<Widget> filhos;
  final double? altura;

  static const _espaco = 12.0;

  @override
  Widget build(BuildContext context) {
    final altura = this.altura;
    final linhas = [
      for (var i = 0; i < filhos.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: filhos[i]),
            const SizedBox(width: _espaco),
            Expanded(
              child: i + 1 < filhos.length
                  ? filhos[i + 1]
                  : const SizedBox.shrink(),
            ),
          ],
        ),
    ];
    return Column(
      children: [
        for (final (i, linha) in linhas.indexed) ...[
          if (i > 0) const SizedBox(height: _espaco),
          if (altura == null)
            Expanded(child: linha)
          else
            SizedBox(height: altura, child: linha),
        ],
      ],
    );
  }
}

/// As cores de uma resposta por imagem, como nas respostas escritas:
/// escolhida a escuro, certa a verde, errada a vermelho (com o visto ou a
/// cruz, para não ficar só na cor).
({Color? contorno, Widget? marca}) _marcaDe(
  BuildContext context,
  EstadoOpcao estado,
) => switch (estado) {
  EstadoOpcao.escolhida => (contorno: context.cores.texto, marca: null),
  EstadoOpcao.certa => (
    contorno: context.cores.verde,
    marca: _Selo(Icones.certo, context.cores.verde),
  ),
  EstadoOpcao.errada => (
    contorno: Cor.perigo,
    marca: const _Selo(Icones.fechar, Cor.perigo),
  ),
  EstadoOpcao.normal => (contorno: null, marca: null),
};

String _estadoFalado(EstadoOpcao estado) => switch (estado) {
  EstadoOpcao.escolhida => ', escolhida',
  EstadoOpcao.certa => ', certa',
  EstadoOpcao.errada => ', errada',
  EstadoOpcao.normal => '',
};

/// Uma fotografia para escolher (`escolhe`, `compara`): a letra no canto
/// e, nas de comparar, o nome em baixo.
class _FotoResposta extends StatelessWidget {
  const _FotoResposta({
    required this.foto,
    required this.letra,
    required this.estado,
    required this.onTap,
    this.nome,
    this.altura,
  });

  final ImagemPergunta foto;
  final String letra;
  final String? nome;
  final EstadoOpcao estado;
  final VoidCallback? onTap;
  final double? altura;

  static const _raio = 22.0;
  static const _borda = 3.0;

  @override
  Widget build(BuildContext context) {
    final (:contorno, :marca) = _marcaDe(context, estado);
    final escolhida = estado == EstadoOpcao.escolhida;
    final nome = this.nome;
    return Tocavel(
      onTap: onTap,
      escolhido: escolhida,
      rotulo:
          'Fotografia $letra${nome == null ? '' : ', $nome'}'
          '${_estadoFalado(estado)}',
      child: AnimatedContainer(
        duration: context.semMovimento ? Duration.zero : Movimento.transicao,
        height: altura,
        padding: const EdgeInsets.all(_borda),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_raio + _borda),
          border: Border.all(
            color: contorno ?? const Color(0x00000000),
            width: _borda,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_raio - 2),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FotoPergunta(foto, raio: 0, rotulo: null),
              if (nome != null)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0x99000000)],
                      stops: [0.55, 1],
                    ),
                  ),
                ),
              Positioned(
                left: 10,
                top: 10,
                child: _Letra(letra, escura: escolhida),
              ),
              if (marca != null) Positioned(right: 10, top: 10, child: marca),
              if (nome != null)
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Text(
                    nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.letra.tituloAba.copyWith(
                      fontSize: 20,
                      height: 1.1,
                      color: CorExtra.branco,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A letra no canto de uma fotografia: branca, ou escura se escolhida.
class _Letra extends StatelessWidget {
  const _Letra(this.letra, {required this.escura});

  final String letra;
  final bool escura;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: escura ? context.cores.texto : context.cores.cartao,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        letra,
        style: context.letra.botao.copyWith(
          fontSize: 15,
          color: escura ? context.cores.sobreTexto : context.cores.verde,
        ),
      ),
    );
  }
}

/// O visto ou a cruz num círculo branco.
class _Selo extends StatelessWidget {
  const _Selo(this.icone, this.cor);

  final String icone;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.cores.cartao,
        shape: BoxShape.circle,
      ),
      child: Icone(icone, cor: cor, tamanho: 18, espessura: 3),
    );
  }
}

/// Uma bandeira para escolher, com o nome do país por baixo.
class _CartaoBandeira extends StatelessWidget {
  const _CartaoBandeira({
    required this.codigo,
    required this.pais,
    required this.estado,
    required this.onTap,
  });

  final String codigo;
  final String pais;
  final EstadoOpcao estado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fundo = switch (estado) {
      EstadoOpcao.escolhida => context.cores.texto,
      EstadoOpcao.certa => context.cores.verdeCheio,
      EstadoOpcao.errada => Cor.perigo,
      EstadoOpcao.normal => context.cores.cartao,
    };
    final claro = estado == EstadoOpcao.normal;
    final marca = _marcaDe(context, estado).marca;
    return Tocavel(
      onTap: onTap,
      escolhido: estado == EstadoOpcao.escolhida,
      rotulo: 'Bandeira, $pais${_estadoFalado(estado)}',
      child: AnimatedContainer(
        duration: context.semMovimento ? Duration.zero : Movimento.transicao,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(Raio.lista),
          border: claro ? Border.all(color: context.cores.contornoBloco) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, limites) => Bandeira(
                        codigo,
                        largura: limites.maxWidth,
                        altura: limites.maxHeight,
                        raio: 10,
                      ),
                    ),
                  ),
                  if (marca != null) Positioned(right: 6, top: 6, child: marca),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pais,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.letra.opcao.copyWith(
                fontWeight: FontWeight.w700,
                color: switch (estado) {
                  EstadoOpcao.normal => context.cores.texto,
                  // Sobre a cor do texto a letra inverte.
                  EstadoOpcao.escolhida => context.cores.sobreTexto,
                  _ => CorExtra.branco,
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O mapa de Moçambique para tocar na província (`no-mapa`). A tocada
/// fica escura; depois de confirmar, a errada fica vermelha e a certa
/// laranja.
class _MapaPergunta extends ConsumerWidget {
  const _MapaPergunta(this.sessao, {required this.onProvincia});

  final SessaoLugar sessao;
  final ValueChanged<String> onProvincia;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapa = ref.watch(mapaMocambiqueProvider).value;
    if (mapa == null) return const SizedBox.expand();
    final escolhida = sessao.provincia;
    final certa = sessao.verificada ? sessao.atual.provincia : null;
    return LayoutBuilder(
      builder: (context, limites) {
        final escala = [
          limites.maxWidth / mapa.largura,
          limites.maxHeight / mapa.altura,
        ].reduce((a, b) => a < b ? a : b);
        final origem = Offset(
          (limites.maxWidth - mapa.largura * escala) / 2,
          (limites.maxHeight - mapa.altura * escala) / 2,
        );
        String? provinciaEm(Offset ponto) {
          final noMapa = (ponto - origem) / escala;
          for (final MapEntry(:key, :value) in mapa.provincias.entries) {
            if (value.contains(noMapa)) return key;
          }
          return null;
        }

        return Semantics(
          label: [
            'Mapa de Moçambique',
            if (escolhida != null) 'escolheste $escolhida',
            if (certa != null) 'a certa é $certa',
          ].join(', '),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: sessao.verificada
                ? null
                : (toque) {
                    final provincia = provinciaEm(toque.localPosition);
                    if (provincia != null) onProvincia(provincia);
                  },
            child: CustomPaint(
              size: Size(limites.maxWidth, limites.maxHeight),
              painter: _PintorMapa(
                cores: context.cores,
                mapa: mapa,
                escala: escala,
                origem: origem,
                escolhida: escolhida,
                certa: certa,
              ),
              // As províncias também se escolhem pelo leitor de ecrã.
              child: _ProvinciasFaladas(
                nomes: mapa.provincias.keys.toList(),
                onProvincia: sessao.verificada ? null : onProvincia,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Botões invisíveis, um por província, só para o leitor de ecrã.
class _ProvinciasFaladas extends StatelessWidget {
  const _ProvinciasFaladas({required this.nomes, required this.onProvincia});

  final List<String> nomes;
  final ValueChanged<String>? onProvincia;

  @override
  Widget build(BuildContext context) {
    final onProvincia = this.onProvincia;
    return Column(
      children: [
        for (final nome in nomes)
          Semantics(
            button: true,
            label: nome,
            onTap: onProvincia == null ? null : () => onProvincia(nome),
            child: const SizedBox(width: 1, height: 1),
          ),
      ],
    );
  }
}

class _PintorMapa extends CustomPainter {
  _PintorMapa({
    required this.cores,
    required this.mapa,
    required this.escala,
    required this.origem,
    required this.escolhida,
    required this.certa,
  });

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  final MapaMocambique mapa;
  final double escala;
  final Offset origem;
  final String? escolhida;
  final String? certa;

  static const EstiloProvincia _verde = (
    face: CorExtra.verdeTopo,
    lado: Cor.sombraBotao,
    padrao: false,
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(origem.dx, origem.dy);
    pintarRelevo(
      canvas,
      mapa,
      escala: escala,
      espessura: 3,
      estilo: (provincia) {
        final face = switch (provincia) {
          _ when provincia == certa && certa != escolhida => Cor.laranja,
          _
              when provincia == escolhida &&
                  certa != null &&
                  certa != escolhida =>
            Cor.perigo,
          _ when provincia == escolhida => cores.texto,
          _ => _verde.face,
        };
        return (face: face, lado: _verde.lado, padrao: false);
      },
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorMapa antigo) =>
      antigo.cores != cores ||
      antigo.escala != escala ||
      antigo.origem != origem ||
      antigo.escolhida != escolhida ||
      antigo.certa != certa ||
      antigo.mapa != mapa;
}
