import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';

/// Um lugar da Volta ao mundo (`9-volta-ao-mundo/2-lugar`), o mesmo ecrã
/// para os 34: a fotografia inteira, a província ou o país, o nome, três
/// factos, o crédito da foto e «Responder a 5 perguntas».
class EcraLugar extends ConsumerWidget {
  const EcraLugar({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider);
    void voltar() => context.voltarOuIr(Rotas.mundo);
    return switch (volta) {
      AsyncValue(:final value?) => switch (value.lugar(id)) {
        final lugar? => _Lugar(lugar),
        // Um lugar que já não existe (ou por rever): volta à entrada.
        null => _Simples(child: ErroCarregar(onTentar: voltar)),
      },
      AsyncError() => _Simples(
        child: ErroCarregar(onTentar: () => ref.invalidate(voltaProvider)),
      ),
      _ => const _Simples(child: ACarregar()),
    };
  }
}

class _Simples extends StatelessWidget {
  const _Simples({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: Topo(onVoltar: () => context.voltarOuIr(Rotas.mundo)),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _Lugar extends StatelessWidget {
  const _Lugar(this.lugar);

  final Lugar lugar;

  /// A folha começa a 452 do cimo do ecrã; a foto vai por baixo dos cantos.
  static const _alturaFoto = 452.0;

  @override
  Widget build(BuildContext context) {
    final cimo = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Cor.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: _alturaFoto + Raio.folha,
                    child: Imagem(lugar.foto, ajuste: BoxFit.cover),
                  ),
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: _alturaFoto,
                          child: _Cabeca(lugar: lugar, cimo: cimo),
                        ),
                        _Folha(lugar),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ColoredBox(
              color: Cor.fundo,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.ecra,
                    8,
                    Margem.ecra,
                    0,
                  ),
                  child: Botao(
                    'Responder a ${lugar.perguntas.length} perguntas',
                    relevo: true,
                    onTap: () => context.push(Rotas.perguntasLugar(lugar.id)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A seta branca e, em baixo, a província e o nome, sobre o véu da foto.
class _Cabeca extends StatelessWidget {
  const _Cabeca({required this.lugar, required this.cimo});

  final Lugar lugar;
  final double cimo;

  static final _nome = Letra.tituloAba.copyWith(
    fontSize: 38,
    height: 1.05,
    letterSpacing: -1.2,
    color: CorExtra.branco,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            CorExtra.veuFoto[1],
            CorExtra.veuFoto[2],
            CorExtra.veuFoto[2],
            CorExtra.veuFoto[1],
          ],
          stops: const [0, 0.25, 0.6, 1],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Margem.ecra - Topo.recuo,
          cimo + 8,
          Margem.ecra,
          Raio.folha + 4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BotaoIcone(
              icone: Icones.voltar,
              rotulo: 'Voltar',
              cor: CorExtra.branco,
              onTap: () => context.voltarOuIr(Rotas.mundo),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(left: Topo.recuo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lugar.onde,
                    style: Letra.opcao.copyWith(color: CorExtra.branco),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      lugar.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _nome,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A folha clara com os três factos e o crédito da fotografia.
class _Folha extends StatelessWidget {
  const _Folha(this.lugar);

  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -Raio.folha),
      child: Container(
        padding: const EdgeInsets.fromLTRB(Margem.ecra, 20, Margem.ecra, 0),
        decoration: const BoxDecoration(
          color: Cor.fundo,
          borderRadius: BorderRadius.vertical(top: Radius.circular(Raio.folha)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, facto) in lugar.factos.indexed) ...[
              if (i > 0) const Divider(height: 1, color: Cor.linha),
              _LinhaFacto(facto),
            ],
            const SizedBox(height: 16),
            Text(
              'Foto: ${lugar.credito}',
              style: Letra.apoio.copyWith(color: Cor.textoSecundario),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhaFacto extends StatelessWidget {
  const _LinhaFacto(this.facto);

  final Facto facto;

  static const _largura = 120.0;

  static final _destaque = Letra.tituloAba.copyWith(
    fontSize: 30,
    letterSpacing: -1,
    color: Cor.verde,
  );

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: _largura,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(facto.destaque, style: _destaque),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                facto.texto,
                style: Letra.opcao.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
