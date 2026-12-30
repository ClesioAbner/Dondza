import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
import '../../disciplinas/widgets/corpo_pergunta.dart';
import '../../mundo/widgets/carimbo.dart';
import 'grelha_opcoes.dart';
import 'pergunta_bandeira.dart';

/// A pergunta de cultura (`10-batalha-de-bandeiras/2-cultura`): a
/// fotografia do país de ponta a ponta, com a bandeira e o nome; por cima
/// da folha, o carimbo que ela vale; «Vale o carimbo», a pergunta e as
/// opções em 2 × 2.
///
/// Sem fotografia, é uma pergunta como as outras, com a imagem.
class CorpoCultura extends StatelessWidget {
  const CorpoCultura({
    super.key,
    required this.pergunta,
    required this.estadoDe,
    required this.onEscolher,
  });

  final PerguntaQuiz pergunta;
  final EstadoOpcao Function(int opcao) estadoDe;

  /// `null` depois de verificar.
  final ValueChanged<int>? onEscolher;

  static const _foto = 205.0;
  static const _carimbo = 112.0;

  @override
  Widget build(BuildContext context) {
    final foto = pergunta.imagem;
    final pais = pergunta.cultura;
    if (foto == null ||
        pais == null ||
        pergunta.forma != FormaPergunta.fotografia) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
        child: CorpoPergunta(
          pergunta: pergunta,
          estadoDe: estadoDe,
          onEscolher: onEscolher,
        ),
      );
    }
    return Column(
      key: ValueKey(pergunta.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _foto + _carimbo * 0.45,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: _foto + Raio.folha,
                child: _Fotografia(
                  foto: foto,
                  credito: pergunta.credito,
                  codigo: pais.codigo,
                  nome: pais.nome,
                ),
              ),
              Positioned(
                top: _foto,
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.cores.fundo,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(Raio.folha),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: _foto - _carimbo * 0.55,
                right: Margem.ecra - 8,
                child: ExcludeSemantics(
                  child: Carimbo(
                    carimbo: pais.codigo,
                    nome: pais.nome,
                    baixo: Carimbo.mundo,
                    lado: _carimbo,
                  ),
                ).surgir(context),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Vale o carimbo',
                style: context.letra.corpo.copyWith(
                  fontSize: 16,
                  color: context.cores.textoSecundario,
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                header: true,
                child: Text(
                  pergunta.enunciado,
                  style: PerguntaBandeira.titulo(context),
                ),
              ).entrar(context),
              const SizedBox(height: 20),
              GrelhaOpcoes(
                pergunta: pergunta,
                estadoDe: estadoDe,
                onEscolher: onEscolher,
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ],
    );
  }
}

/// A fotografia com o véu de baixo, a bandeira e o nome do país, e o autor
/// no canto de cima.
class _Fotografia extends StatelessWidget {
  const _Fotografia({
    required this.foto,
    required this.credito,
    required this.codigo,
    required this.nome,
  });

  final String foto;
  final String? credito;
  final String codigo;
  final String nome;

  /// O véu escuro por baixo do nome, para se ler sobre qualquer foto.
  static final _veu = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: const [0.4, 1],
    colors: [CorExtra.veuFoto[2], CorExtra.veuFoto[1]],
  );

  @override
  Widget build(BuildContext context) {
    final credito = this.credito;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          image: true,
          label: 'Fotografia: $nome',
          child: Imagem(foto, ajuste: BoxFit.cover, reduzir: true),
        ),
        DecoratedBox(decoration: BoxDecoration(gradient: _veu)),
        if (credito != null)
          Positioned(
            top: 8,
            right: 8,
            left: 8,
            child: Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: CorExtra.veuFolha,
                  borderRadius: BorderRadius.circular(Raio.botaoPequeno),
                ),
                child: Text(
                  credito,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.apoio.copyWith(color: CorExtra.branco),
                ),
              ),
            ),
          ),
        Positioned(
          left: Margem.ecra - 6,
          right: 150,
          bottom: Raio.folha + 14,
          child: Row(
            children: [
              Bandeira(codigo, largura: 46, altura: 34),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.tituloAba.copyWith(
                    fontSize: 30,
                    letterSpacing: -0.9,
                    color: CorExtra.branco,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
