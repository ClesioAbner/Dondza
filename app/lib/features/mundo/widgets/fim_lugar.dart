import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/lugar.dart';
import '../domain/volta.dart';
import 'anel_zona.dart';
import 'carimbo.dart';
import 'cartao_lugar.dart';
import 'foto_com_veu.dart';

/// O fim das perguntas de um lugar, com alguma errada (`5-faltam-2`): as
/// erradas voltam agora, com as opções baralhadas. As certas já ficaram.
class FaltamLugar extends StatelessWidget {
  const FaltamLugar({
    super.key,
    required this.lugar,
    required this.erradas,
    required this.certas,
    required this.total,
    required this.volta,
    required this.onSair,
    required this.onOutraVez,
  });

  final Lugar lugar;
  final List<PerguntaLugar> erradas;

  /// As certas desta volta ao lugar, de [total].
  final int certas;
  final int total;

  /// A volta já com as certas guardadas.
  final VoltaAoMundo volta;
  final VoidCallback onSair;
  final VoidCallback onOutraVez;

  static TextStyle _titulo(BuildContext context) => context.letra.tituloAba
      .copyWith(fontSize: 46, height: 1.05, letterSpacing: -1.6);
  static TextStyle _texto(BuildContext context) =>
      context.letra.corpo.copyWith(fontSize: 18, height: 1.3);

  @override
  Widget build(BuildContext context) {
    final faltam = erradas.length;
    final zona = volta.zonaDe(lugar);
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra - Topo.recuo,
                8,
                Margem.ecra,
                0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: BotaoIcone(
                  icone: Icones.fechar,
                  rotulo: 'Sair',
                  onTap: onSair,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  0,
                  Margem.ecra,
                  16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                liveRegion: true,
                                child: Text(
                                  faltam == 1 ? 'Falta 1.' : 'Faltam $faltam.',
                                  style: _titulo(context),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Acertaste $certas de $total.\n'
                                '${faltam == 1 ? 'Esta volta agora.' : 'Estas ${_porExtenso(faltam)} voltam agora.'}',
                                style: _texto(context),
                              ),
                            ],
                          ),
                        ),
                        const DondoReaccao(
                          EstadoDondo.espera,
                          tamanho: 118,
                          adormecerApos: null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    for (final pergunta in erradas) ...[
                      _CartaoErrada(pergunta: pergunta, lugar: lugar),
                      const SizedBox(height: 12),
                    ],
                    if (zona != null) ...[
                      const SizedBox(height: 8),
                      MergeSemantics(
                        child: Row(
                          children: [
                            AnelZona(
                              zona: zona.id,
                              lugares: volta.lugaresDa(zona).length,
                              feitos: volta.feitosNa(zona),
                              lado: 70,
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${volta.certasNa(zona)} de '
                                    '${volta.perguntasDa(zona)} certas',
                                    style: context.letra.destaque.copyWith(
                                      fontSize: 20,
                                    ),
                                  ),
                                  Text(
                                    'Com as ${volta.perguntasDa(zona)}, '
                                    'vem o carimbo.',
                                    style: _texto(context)
                                        .copyWith(fontSize: 17.5),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra,
                8,
                Margem.ecra,
                16,
              ),
              child: Botao('Tentar outra vez', onTap: onOutraVez),
            ),
          ],
        ),
      ),
    );
  }

  /// «duas», «três»… (as perguntas são femininas); a partir de 7, o
  /// número.
  static String _porExtenso(int n) => switch (n) {
    2 => 'duas',
    3 => 'três',
    4 => 'quatro',
    5 => 'cinco',
    6 => 'seis',
    _ => '$n',
  };
}

/// Uma pergunta errada: a fotografia dela com o texto por cima.
class _CartaoErrada extends StatelessWidget {
  const _CartaoErrada({required this.pergunta, required this.lugar});

  final PerguntaLugar pergunta;
  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    final foto =
        pergunta.imagem?.foto ??
        pergunta.imagens.firstOrNull?.foto ??
        lugar.foto;
    return FotoComVeu(
      foto: foto,
      altura: 172,
      raio: Raio.cartaoFoto,
      veuEmCima: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Align(
        alignment: Alignment.topLeft,
        child: Text(
          pergunta.pergunta,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: context.letra.tituloAba.copyWith(
            fontSize: 22,
            height: 1.2,
            color: CorExtra.branco,
          ),
        ),
      ),
    );
  }
}

/// O fim de um lugar com as 6 certas (`5-lugar-feito`): a fotografia com o
/// visto, o anel da zona com o novo bocado a pintar-se e o lugar a seguir.
class LugarFeito extends StatelessWidget {
  const LugarFeito({
    super.key,
    required this.lugar,
    required this.volta,
    required this.onSair,
    required this.onSeguinte,
  });

  final Lugar lugar;

  /// A volta já com este lugar feito.
  final VoltaAoMundo volta;
  final VoidCallback onSair;

  /// Abre [seguinte]; sem ele, volta à entrada.
  final ValueChanged<Lugar?> onSeguinte;

  static const _alturaFoto = 330.0;

  /// O próximo da mesma zona; sem nenhum, o próximo da viagem.
  Lugar? get seguinte {
    final zona = volta.zonaDe(lugar);
    return (zona == null ? null : volta.aSeguirNa(zona)) ?? volta.aSeguir;
  }

  @override
  Widget build(BuildContext context) {
    final zona = volta.zonaDe(lugar);
    final seguinte = this.seguinte;
    final faltam = zona == null ? 0 : volta.lugaresPorFazer(zona);
    final titulo = switch ((zona, faltam)) {
      (null, _) => 'Já conheces ${lugar.nome}.',
      (final z?, 0) => 'Já conheces ${z.nome}.',
      (final z?, 1) => 'Falta 1 lugar para o carimbo ${z.comDe}.',
      (final z?, final n) => 'Faltam $n lugares para o carimbo ${z.comDe}.',
    };
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FotoFeito(lugar: lugar, onSair: onSair),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Margem.ecra,
                        28,
                        Margem.ecra,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              if (zona != null) ...[
                                AnelZona(
                                  zona: zona.id,
                                  lugares: volta.lugaresDa(zona).length,
                                  feitos: volta.feitosNa(zona),
                                  lado: 122,
                                  pintarUltimo: true,
                                ),
                                const SizedBox(width: 22),
                              ],
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  liveRegion: true,
                                  child: Text(
                                    titulo,
                                    style: context.letra.tituloAba.copyWith(
                                      fontSize: 30,
                                      height: 1.12,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (seguinte != null) ...[
                            const SizedBox(height: 32),
                            Tocavel(
                              onTap: () => onSeguinte(seguinte),
                              rotulo: 'A seguir, ${seguinte.nome}',
                              child: FotoComVeu(
                                foto: seguinte.foto,
                                altura: 222,
                                raio: Raio.cartaoFoto,
                                padding: const EdgeInsets.fromLTRB(
                                  14,
                                  14,
                                  18,
                                  18,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SeloASeguir(),
                                    const Spacer(),
                                    Text(
                                      seguinte.nome,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.letra.tituloAba.copyWith(
                                        fontSize: 24,
                                        color: CorExtra.branco,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  0,
                ),
                child: Botao('Continuar', onTap: () => onSeguinte(seguinte)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A fotografia do lugar feito, com o ×, o nome, «6 de 6 certas» e o
/// visto.
class _FotoFeito extends StatelessWidget {
  const _FotoFeito({required this.lugar, required this.onSair});

  final Lugar lugar;
  final VoidCallback onSair;

  @override
  Widget build(BuildContext context) {
    final total = lugar.perguntas.length;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(Raio.folha + 12),
      ),
      child: SizedBox(
        height: LugarFeito._alturaFoto,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Imagem(lugar.foto, ajuste: BoxFit.cover, reduzir: true),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    CorExtra.veuFoto[2],
                    CorExtra.veuFoto[2],
                    CorExtra.veuFoto[0],
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra - Topo.recuo,
                  8,
                  Margem.ecra,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: const BoxDecoration(
                        color: CorExtra.veuFolha,
                        shape: BoxShape.circle,
                      ),
                      child: BotaoIcone(
                        icone: Icones.fechar,
                        rotulo: 'Sair',
                        cor: CorExtra.branco,
                        onTap: onSair,
                      ),
                    ),
                    const Spacer(),
                    MergeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.only(left: Topo.recuo),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    lugar.nome,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.letra.tituloAba.copyWith(
                                      fontSize: 34,
                                      height: 1.05,
                                      letterSpacing: -1.2,
                                      color: CorExtra.branco,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$total de $total certas',
                                    style: context.letra.destaque.copyWith(
                                      fontSize: 18,
                                      color: CorExtra.branco,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: CorExtra.branco,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icone(
                                  Icones.certo,
                                  cor: Cor.verde,
                                  tamanho: 28,
                                  espessura: 3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O carimbo de uma zona acabado de ganhar (`5-carimbado`): o topo verde
/// com «Carimbado!» e o carimbo a cair, os lugares da zona e o Dondo a
/// dizer qual é a zona seguinte. Um só ecrã para as 8 zonas.
class CarimbadoZona extends StatefulWidget {
  const CarimbadoZona({
    super.key,
    required this.zona,
    required this.volta,
    required this.onPassaporte,
  });

  final Zona zona;

  /// A volta já com o carimbo.
  final VoltaAoMundo volta;
  final VoidCallback onPassaporte;

  static const _carimbo = 256.0;

  /// Onde começa o carimbo, abaixo da barra de estado.
  static const _cimoCarimbo = 100.0;

  /// O topo verde acaba 20 antes do fundo do carimbo.
  static const _alturaTopo = _cimoCarimbo + _carimbo - 20;

  /// O carimbo cai de 1,4 para 1 em 220 ms.
  static const _cair = Duration(milliseconds: 220);

  @override
  State<CarimbadoZona> createState() => _EstadoCarimbado();
}

class _EstadoCarimbado extends State<CarimbadoZona> {
  @override
  void initState() {
    super.initState();
    // Uma vibração curta, quando o carimbo bate no papel.
    Future<void>.delayed(CarimbadoZona._cair, () {
      if (mounted) HapticFeedback.mediumImpact().ignore();
    });
  }

  /// «Agora o Sul: Ponta do Ouro, Praia do Bilene, Praia do Tofo e
  /// Bazaruto.»; no fim da viagem, quantos lugares já conhece.
  String _balao() {
    final volta = widget.volta;
    final zonas = volta.zonas;
    final depois = zonas.skip(zonas.indexOf(widget.zona) + 1);
    final seguinte =
        depois.where((z) => !volta.carimbada(z)).firstOrNull ??
        zonas.where((z) => !volta.carimbada(z)).firstOrNull;
    if (seguinte == null) {
      return 'Já conheces os ${volta.lugares.length} lugares.';
    }
    final nomes = [for (final l in volta.lugaresDa(seguinte)) l.nome];
    final lista = nomes.length < 2
        ? nomes.join()
        : '${nomes.sublist(0, nomes.length - 1).join(', ')} e ${nomes.last}';
    return 'Agora ${seguinte.comArtigo}: $lista.';
  }

  @override
  Widget build(BuildContext context) {
    final zona = widget.zona;
    final volta = widget.volta;
    final lugares = volta.lugaresDa(zona);
    final cimo = MediaQuery.paddingOf(context).top;
    const topo = CarimbadoZona._alturaTopo;
    const lado = CarimbadoZona._carimbo;
    final carimbo = CarimboZona(
      zona: zona,
      dia: volta.carimbos[zona.id] ?? DateTime.now(),
      lado: lado,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: cimo + CarimbadoZona._cimoCarimbo + lado,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: cimo + topo,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: Cor.verdeEscuro,
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(Raio.folha + 12),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: cimo + 26,
                            left: Margem.ecra,
                            right: Margem.ecra,
                            child: Semantics(
                              header: true,
                              liveRegion: true,
                              child: Text(
                                'Carimbado!',
                                textAlign: TextAlign.center,
                                style: context.letra.tituloAba.copyWith(
                                  fontSize: 44,
                                  letterSpacing: -1.6,
                                  color: CorExtra.branco,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: cimo + CarimbadoZona._cimoCarimbo,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: context.semMovimento
                                  ? carimbo
                                  : TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 1.4, end: 1),
                                      duration: CarimbadoZona._cair,
                                      curve: Curves.easeIn,
                                      builder: (_, escala, filho) =>
                                          Transform.scale(
                                            scale: escala,
                                            child: filho,
                                          ),
                                      child: carimbo,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Margem.ecra,
                        24,
                        Margem.ecra,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Já conheces ${zona.nome}.',
                            style: context.letra.tituloAba.copyWith(
                              fontSize: 34,
                              letterSpacing: -1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${lugares.length} lugares, '
                            '${volta.perguntasDa(zona)} perguntas certas.',
                            style: context.letra.corpo.copyWith(fontSize: 19),
                          ),
                          const SizedBox(height: 20),
                          _Miniaturas(lugares),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const DondoReaccao(
                                EstadoDondo.festeja,
                                tamanho: 120,
                                adormecerApos: null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: BalaoFala(_balao())),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  0,
                ),
                child: Botao('Ver o passaporte', onTap: widget.onPassaporte),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// As fotografias dos lugares da zona, lado a lado.
class _Miniaturas extends StatelessWidget {
  const _Miniaturas(this.lugares);

  final List<Lugar> lugares;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (i, lugar) in lugares.indexed) ...[
            if (i > 0) const SizedBox(width: 7),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Raio.campo),
                child: SizedBox(
                  height: 78,
                  child: Imagem(
                    lugar.foto,
                    ajuste: BoxFit.cover,
                    reduzir: true,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
