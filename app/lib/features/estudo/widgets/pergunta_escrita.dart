import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/estudo.dart';
import '../domain/sessao_estudo.dart';
import 'excerto_documento.dart';
import 'folha_pautada.dart';
import 'pergunta_escolha.dart';

/// Uma pergunta de escrever (`9-escrever`): a folha de caderno, «Uma ou
/// duas frases chegam.» e «Pedir dica» (3 por dia; sem dicas, «Amanhã há
/// mais» a cinzento).
class PerguntaEscrita extends StatelessWidget {
  const PerguntaEscrita({
    super.key,
    required this.sessao,
    required this.controlador,
    required this.onEscrever,
    required this.dicasHoje,
    required this.onPedirDica,
  });

  final SessaoEstudo sessao;
  final TextEditingController controlador;
  final ValueChanged<String> onEscrever;
  final int dicasHoje;
  final VoidCallback onPedirDica;

  @override
  Widget build(BuildContext context) {
    final pergunta = sessao.atual;
    final dica = sessao.dica;
    final semDicas = dicasHoje == 0 && dica == null;
    final apoio = context.letra.corpo.copyWith(
      fontSize: 14.5,
      color: context.cores.textoSecundario,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        key: ValueKey(pergunta.id),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TituloEstudo(pergunta.enunciado, comFigura: true),
          const SizedBox(height: 6),
          Text('Escreve com as tuas palavras.', style: apoio),
          const SizedBox(height: 16),
          FolhaPautada(
            controlador: controlador,
            onMudar: onEscrever,
            entrelinha: 34,
            tamanhoLetra: 18,
            rotulo: 'A tua resposta',
          ),
          if (dica != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: context.cores.laranjaFundo,
                borderRadius: BorderRadius.circular(Raio.campo),
              ),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  dica,
                  style: context.letra.corpo.copyWith(
                    fontSize: 15,
                    color: context.cores.laranjaTexto,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: Text('Uma ou duas frases chegam.', style: apoio)),
              _BotaoDica(
                semDicas ? 'Amanhã há mais' : 'Pedir dica',
                onTap: semDicas || dica != null ? null : onPedirDica,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// «Pedir dica» à medida do texto, ao lado de «Uma ou duas frases
/// chegam.»: o [Botao.texto] ocupa a largura toda. Desligado, a cinzento.
class _BotaoDica extends StatelessWidget {
  const _BotaoDica(this.texto, {required this.onTap});

  final String texto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tocavel(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Altura.toque),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Center(
          widthFactor: 1,
          child: Text(
            texto,
            style: context.letra.botao.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: onTap == null
                  ? context.cores.textoApagado
                  : context.cores.verdeEscuro,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Depois de comparar (`10-comparar`): o título pelas ideias ditas, a
/// resposta escrita, o pedaço do documento e cada ideia, com visto ou
/// «Faltou».
class ComparacaoEscrita extends StatelessWidget {
  const ComparacaoEscrita({
    super.key,
    required this.sessao,
    required this.correcao,
  });

  final SessaoEstudo sessao;
  final CorrecaoAberta correcao;

  @override
  Widget build(BuildContext context) {
    final excerto = correcao.excerto;
    final rotulo = context.letra.botao.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w800,
      color: context.cores.texto,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              correcao.titulo,
              style: TextStyle(
                fontFamily: Letra.familia,
                fontSize: 34,
                fontWeight: FontWeight.w800,
                height: 1.08,
                letterSpacing: -1.3,
                color: correcao.certa ? context.cores.verde : Cor.perigo,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sessao.atual.enunciado,
            style: context.letra.corpo.copyWith(
              fontSize: 16,
              color: context.cores.textoSecundario,
            ),
          ),
          const SizedBox(height: 18),
          Text('A tua resposta', style: rotulo),
          const SizedBox(height: 6),
          FolhaPautada(
            texto: sessao.texto,
            linhas: 3,
            entrelinha: 28,
            tamanhoLetra: 16.5,
          ),
          if (excerto != null) ...[
            const SizedBox(height: 20),
            ExcertoDoDocumento(excerto),
          ],
          if (correcao.ideias.isNotEmpty) ...[
            const SizedBox(height: 14),
            for (final (i, ideia) in correcao.ideias.indexed) ...[
              if (i > 0) Divider(height: 1, color: context.cores.separador),
              _Ideia(ideia),
            ],
          ],
        ],
      ),
    );
  }
}

/// Uma ideia do documento: dita, com o visto verde; em falta, a cinzento
/// com «Faltou» (por palavras, não só pela cor).
class _Ideia extends StatelessWidget {
  const _Ideia(this.ideia);

  final IdeiaComparada ideia;

  @override
  Widget build(BuildContext context) {
    final dita = ideia.dita;
    return Semantics(
      label: '${ideia.texto}, ${dita ? 'disseste' : 'faltou'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: dita
                  ? Icone(
                      Icones.certo,
                      cor: context.cores.verde,
                      tamanho: 18,
                      espessura: 3,
                    )
                  : null,
            ),
            Expanded(
              child: Text(
                ideia.texto,
                style: context.letra.corpo.copyWith(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w600,
                  color: dita
                      ? context.cores.texto
                      : context.cores.textoSecundario,
                ),
              ),
            ),
            if (!dita)
              Text(
                'Faltou',
                style: context.letra.botao.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: context.cores.textoSecundario,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
