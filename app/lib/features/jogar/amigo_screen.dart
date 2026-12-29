import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'data/repositorio_amigos.dart';
import 'domain/amigo.dart';
import 'widgets/folha_desafio.dart';

/// Desafia um amigo (`6-jogar/5-desafia-um-amigo`): a lista dos amigos
/// (quem te ganhou da última vez primeiro), o resumo da última batalha e a
/// folha com uma frase pronta. «Outra frase» passa à seguinte; só há
/// frases do ficheiro, nunca texto livre. «Enviar desafio» manda uma
/// notificação; sem amigos, só «Convidar».
class EcraDesafiarAmigo extends ConsumerStatefulWidget {
  const EcraDesafiarAmigo({super.key});

  @override
  ConsumerState<EcraDesafiarAmigo> createState() => _EstadoDesafiar();
}

class _EstadoDesafiar extends ConsumerState<EcraDesafiarAmigo> {
  String? _escolhido;
  var _frase = 0;
  var _aEnviar = false;

  void _voltar() => context.voltarOuIr(Rotas.jogar);

  Future<void> _convidar() async {
    try {
      await ref.read(partilhaProvider).partilhar(Partilha.convite);
    } on Object {
      if (mounted) avisarFalha(context, 'Não foi possível partilhar.');
    }
  }

  Future<void> _enviar(Amigo amigo, String frase) async {
    setState(() => _aEnviar = true);
    try {
      final ligado = await ref
          .read(repositorioAmigosProvider)
          .desafiar(amigo, frase);
      if (!mounted) return;
      final nome = amigo.jogador.nome;
      avisarFalha(
        context,
        ligado
            ? 'Desafio enviado. $nome recebe-o já.'
            : 'Desafio enviado. Fica à espera de $nome durante '
                  '${esperaDesafio.inHours} horas.',
      );
      _voltar();
    } on Object {
      if (mounted) {
        setState(() => _aEnviar = false);
        avisarFalha(context, 'Sem ligação. Tenta outra vez.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final amigos = ref.watch(amigosProvider);
    final frases = ref.watch(frasesDesafioProvider);
    final titulo = Semantics(
      header: true,
      child: Text(
        'Desafia um amigo',
        style: Letra.tituloAba.copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: -1.2,
        ),
      ),
    );

    if (amigos.hasError || frases.hasError) {
      return EcraPasso(
        onVoltar: _voltar,
        filhos: [
          titulo,
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref
                ..invalidate(amigosProvider)
                ..invalidate(frasesDesafioProvider),
            ),
          ),
        ],
      );
    }
    final lista = amigos.value;
    final textos = frases.value;
    if (lista == null || textos == null) {
      return EcraPasso(
        onVoltar: _voltar,
        filhos: [
          titulo,
          const Expanded(child: ACarregar()),
        ],
      );
    }
    if (lista.isEmpty) {
      return EcraPasso(
        onVoltar: _voltar,
        filhos: [
          titulo,
          const Spacer(),
          const Center(child: DondoReaccao(EstadoDondo.recebe, tamanho: 200)),
          const SizedBox(height: 18),
          const TituloEcra('Ainda não tens amigos aqui', centrado: true),
          const SizedBox(height: 8),
          const SubtituloEcra(
            'Convida a tua turma para jogar contigo.',
            centrado: true,
          ),
          const Spacer(),
        ],
        rodape: Botao('Convidar', relevo: true, onTap: _convidar),
      );
    }

    final amigo = lista.firstWhere(
      (a) => a.jogador.id == _escolhido,
      orElse: () => lista.first,
    );
    final opcoes = textos.de(amigo.grupo);
    final frase = opcoes[_frase % opcoes.length];
    final eu = ref.watch(contaProvider.select((c) => c.perfil?.primeiroNome));
    return EcraPasso(
      onVoltar: _voltar,
      filhos: [
        titulo,
        const SizedBox(height: 16),
        _ListaAmigos(
          amigos: lista,
          escolhido: amigo,
          onEscolher: (a) => setState(() {
            _escolhido = a.jogador.id;
            _frase = 0;
          }),
          onConvidar: _convidar,
        ),
        const SizedBox(height: 18),
        Text(
          amigo.resumo,
          style: Letra.corpo.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: Cor.textoSecundario,
          ),
        ),
        const SizedBox(height: 18),
        FolhaDesafio(
          para: amigo.jogador.nome,
          frase: frase,
          assinatura: eu ?? '',
        ),
        const SizedBox(height: 18),
        Center(child: _OutraFrase(onTap: () => setState(() => _frase++))),
        const SizedBox(height: 12),
      ],
      rodape: Botao(
        'Enviar desafio',
        relevo: true,
        onTap: _aEnviar ? null : () => _enviar(amigo, frase),
      ),
    );
  }
}

/// Os amigos numa fila que desliza, e «Convidar» no fim. A fila vai de
/// ponta a ponta do ecrã: cinco cabem sem deslizar.
class _ListaAmigos extends StatelessWidget {
  const _ListaAmigos({
    required this.amigos,
    required this.escolhido,
    required this.onEscolher,
    required this.onConvidar,
  });

  final List<Amigo> amigos;
  final Amigo escolhido;
  final ValueChanged<Amigo> onEscolher;
  final VoidCallback onConvidar;

  static const _foto = 60.0;

  /// Da borda do ecrã à primeira fotografia.
  static const _margem = 8.0;

  @override
  Widget build(BuildContext context) {
    // 112 com a letra normal; o nome (16) pode crescer.
    final aMais = MediaQuery.textScalerOf(context).scale(16) - 16;
    return SizedBox(
      height: 112 + aMais * 1.4,
      child: OverflowBox(
        maxWidth: MediaQuery.sizeOf(context).width,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: _margem),
          children: [
            for (final amigo in amigos)
              _Pessoa(
                nome: amigo.jogador.nome,
                escolhido: amigo == escolhido,
                onTap: () => onEscolher(amigo),
                foto: Avatar(
                  id: amigo.jogador.id,
                  foto: amigo.jogador.foto,
                  tamanho: _foto,
                  anel: amigo == escolhido ? 3 : 2,
                  corAnel: amigo == escolhido ? Cor.laranja : CorExtra.branco,
                  descricao: amigo.jogador.nome,
                ),
              ),
            _Pessoa(
              nome: 'Convidar',
              escolhido: false,
              onTap: onConvidar,
              foto: Container(
                width: _foto,
                height: _foto,
                decoration: BoxDecoration(
                  color: CorExtra.branco,
                  shape: BoxShape.circle,
                  border: Border.all(color: CorExtra.contorno, width: 1.5),
                ),
                child: const Center(
                  child: Icone(Icones.mais, cor: Cor.texto, tamanho: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pessoa extends StatelessWidget {
  const _Pessoa({
    required this.nome,
    required this.escolhido,
    required this.onTap,
    required this.foto,
  });

  final String nome;
  final bool escolhido;
  final VoidCallback onTap;
  final Widget foto;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: nome,
      escolhido: escolhido,
      child: SizedBox(
        width: 75,
        child: Column(
          children: [
            const SizedBox(height: 6),
            foto,
            const SizedBox(height: 10),
            Text(
              nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Letra.botao.copyWith(
                fontSize: 16,
                fontWeight: escolhido ? FontWeight.w800 : FontWeight.w600,
                color: Cor.texto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «Outra frase», pequeno e ao centro.
class _OutraFrase extends StatelessWidget {
  const _OutraFrase({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      child: Container(
        height: Altura.toque,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: CorExtra.botaoSuave,
          borderRadius: BorderRadius.circular(Raio.botao),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icone(Icones.outraVez, cor: Cor.verde, tamanho: 20),
            const SizedBox(width: 10),
            Text(
              'Outra frase',
              style: Letra.botao.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
