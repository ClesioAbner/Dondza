import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../salas/widgets/folha_codigo.dart';
import 'aviso_jogar.dart';
import 'domain/duelo.dart';
import 'widgets/folha_treino.dart';

/// A aba Jogar (`6-jogar/1-jogar`): a «Batalha rápida» com um só botão,
/// «Jogar agora», que encontra alguém sem ter de escolher. Por baixo, os
/// outros modos em cadernos: com um amigo, a sala da turma, sozinho e o
/// Duelo de bandeiras.
class EcraJogar extends ConsumerStatefulWidget {
  const EcraJogar({super.key});

  @override
  ConsumerState<EcraJogar> createState() => _EstadoJogar();
}

class _EstadoJogar extends ConsumerState<EcraJogar> {
  /// Quanto tempo o aviso do fim do treino fica à vista.
  static const duracaoAviso = Duration(seconds: 3);

  Timer? _fimAviso;

  @override
  void dispose() {
    _fimAviso?.cancel();
    super.dispose();
  }

  /// «Sozinho»: a folha do treino → o treino. Ao voltar, o aviso «Treino
  /// guardado» (se chegou ao fim) fica uns segundos.
  Future<void> _sozinho() async {
    final pedido = await abrirFolhaTreino(context);
    if (pedido == null || !mounted) return;
    await context.push<void>(
      Rotas.treino(pedido.disciplina, pedido.quantidade),
    );
    if (!mounted || ref.read(avisoJogarProvider) == null) return;
    _fimAviso?.cancel();
    _fimAviso = Timer(duracaoAviso, () {
      if (mounted) ref.read(avisoJogarProvider.notifier).limpar();
    });
  }

  /// «Sala da turma»: criar uma sala ou entrar com o código.
  Future<void> _sala() async {
    final escolha = await abrirFolha<_Sala>(
      context,
      titulo: 'Sala da turma',
      conteudo: (context) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Botao(
              'Criar sala',
              relevo: true,
              onTap: () => Navigator.of(context).pop(_Sala.criar),
            ),
            const SizedBox(height: 10),
            Botao.contorno(
              'Entrar com código',
              onTap: () => Navigator.of(context).pop(_Sala.entrar),
            ),
          ],
        ),
      ),
    );
    if (!mounted || escolha == null) return;
    switch (escolha) {
      case _Sala.criar:
        await context.push<void>(Rotas.criarSala);
      case _Sala.entrar:
        final sala = await abrirFolhaCodigo(context);
        if (sala != null && mounted) {
          await context.push<void>(Rotas.sala(sala.codigo));
        }
    }
  }

  /// As Dúvidas ainda não têm desenho no fluxo novo.
  void _duvidas() => avisarFalha(context, 'As Dúvidas chegam em breve.');

  /// «5, 10 ou 20».
  static String get _quantidades {
    final todas = [for (final n in quantidadesTreino) '$n'];
    final ultima = todas.removeLast();
    return '${todas.join(', ')} ou $ultima';
  }

  @override
  Widget build(BuildContext context) {
    final aviso = ref.watch(avisoJogarProvider);
    final modos = [
      (
        nome: 'Com um amigo',
        imagem: 'modo_amigo.png',
        estado: 'Escolher',
        destaque: true,
        bandeira: false,
        onTap: () => context.push(Rotas.amigo),
      ),
      (
        nome: 'Sala da turma',
        imagem: 'modo_sala.svg',
        estado: 'Criar ou entrar',
        destaque: false,
        bandeira: false,
        onTap: _sala,
      ),
      (
        nome: 'Sozinho',
        imagem: 'modo_sozinho.svg',
        estado: _quantidades,
        destaque: false,
        bandeira: false,
        onTap: _sozinho,
      ),
      (
        nome: 'Duelo de bandeiras',
        imagem: 'fl_mz.svg',
        estado: '4 amigos',
        destaque: false,
        bandeira: true,
        onTap: () => context.push(Rotas.bandeiras),
      ),
    ];
    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Margem.abas, 4, Margem.abas, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Jogar',
                          style: Letra.tituloAba.copyWith(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.2,
                          ),
                        ),
                      ),
                    ),
                    _Ligacao('Tirar dúvidas', onTap: _duvidas),
                  ],
                ),
                const SizedBox(height: 46),
                _BatalhaRapida(onJogar: () => context.push(Rotas.procurar()))
                    .entrar(context),
                const SizedBox(height: 30),
                Semantics(
                  header: true,
                  child: Text(
                    'Ou joga de outra forma',
                    style: Letra.titulo.copyWith(fontSize: 22),
                  ),
                ),
                const SizedBox(height: 12),
                for (final (i, modo) in modos.indexed) ...[
                  if (i > 0) const SizedBox(height: CartaoCaderno.intervalo),
                  CartaoCaderno(
                    nome: modo.nome,
                    imagem: modo.imagem,
                    estado: modo.estado,
                    destaque: modo.destaque,
                    bandeira: modo.bandeira,
                    tamanho: TamanhoCaderno.jogar,
                    desvio: CartaoCaderno.desvioDe(i),
                    onTap: modo.onTap,
                  ).entrar(context, atraso: Duration(milliseconds: 40 * i)),
                ],
              ],
            ),
          ),
          if (aviso != null)
            Positioned(
              left: Margem.ecra,
              right: Margem.ecra,
              bottom: 12,
              child: AvisoFeito(aviso)
                  .entrar(context, atraso: const Duration(milliseconds: 300)),
            ),
        ],
      ),
    );
  }
}

enum _Sala { criar, entrar }

/// O cartão verde «Batalha rápida», com o Dondo a festejar a sair por cima
/// e o botão branco «Jogar agora».
class _BatalhaRapida extends StatelessWidget {
  const _BatalhaRapida({required this.onJogar});

  final VoidCallback onJogar;

  static const _dondo = 230.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 30, 20, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Raio.cartaoGrande),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Cor.verde, Cor.verdeEscuro],
            ),
            boxShadow: Sombra.suave,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.58,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Batalha rápida',
                        style: Letra.tituloAba.copyWith(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.8,
                          height: 1,
                          color: CorExtra.branco,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${RegrasDuelo.perguntas} perguntas contra alguém do '
                      'teu nível.',
                      style: Letra.corpo.copyWith(
                        fontSize: 18,
                        color: CorExtra.textoSobreVerde,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Botao.branco(
                'Jogar agora',
                relevo: true,
                simbolo: const _Triangulo(),
                onTap: onJogar,
              ),
            ],
          ),
        ),
        const Positioned(
          right: -6,
          top: -40,
          child: ExcludeSemantics(
            child: DondoReaccao(
              EstadoDondo.explica,
              pose: PoseDondo.festa,
              tamanho: _dondo,
            ),
          ),
        ),
      ],
    );
  }
}

/// O triângulo laranja de «Jogar agora».
class _Triangulo extends StatelessWidget {
  const _Triangulo();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 16,
      height: 18,
      child: CustomPaint(painter: _PintorTriangulo()),
    );
  }
}

class _PintorTriangulo extends CustomPainter {
  const _PintorTriangulo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, size.height / 2)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = Cor.laranja,
    );
  }

  @override
  bool shouldRepaint(_PintorTriangulo antigo) => false;
}

/// Uma ligação verde no topo («Tirar dúvidas»), com 48 de alvo.
class _Ligacao extends StatelessWidget {
  const _Ligacao(this.texto, {required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Altura.toque),
        child: Center(
          widthFactor: 1,
          child: Text(
            texto,
            style: Letra.tituloCartao.copyWith(fontSize: 17, color: Cor.verde),
          ),
        ),
      ),
    );
  }
}
