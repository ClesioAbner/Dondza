import 'dart:async';

import 'package:dondza/features/estudo/controlador_criacao.dart';
import 'package:dondza/features/estudo/data/gerador_perguntas.dart';
import 'package:dondza/features/estudo/data/repositorio_estudo.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:dondza/features/estudo/domain/estudo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_estudo.dart';

/// A criação de uma sessão (A criar): sair não cancela, «Cancelar» apaga
/// o que chega tarde, e o progresso só aparece se o repositório o der.
void main() {
  const pedido = PedidoPerguntas(
    tipo: TipoPergunta.escolhaMultipla,
    quantidade: 10,
  );

  late RepositorioEstudoLocal repositorio;
  late ProviderContainer container;

  ControladorCriacao controlador() =>
      container.read(controladorCriacaoProvider.notifier);
  Criacao? estado() => container.read(controladorCriacaoProvider);

  void preparar(RepositorioEstudoLocal repo) {
    repositorio = repo;
    container = ProviderContainer(
      overrides: [repositorioEstudoProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    // Mantém o controlador vivo, como o ecrã.
    container.listen(controladorCriacaoProvider, (_, _) {});
  }

  test('cria: A criar → Pronta, e o documento fica guardado', () async {
    preparar(RepositorioEstudoLocal(gerador: GeradorFixo([fotossintese])));
    final aCriar = controlador().criar(celulaLida, pedido);
    expect(estado(), isA<ACriar>());
    expect((estado()! as ACriar).progresso, isNull);
    await aCriar;

    final pronta = estado()! as Pronta;
    expect(pronta.documento.perguntas, hasLength(1));
    expect(await repositorio.documentos(), hasLength(1));
  });

  test('«Cancelar» a meio apaga o documento que chega tarde', () async {
    final lento = _GeradorLento();
    preparar(RepositorioEstudoLocal(gerador: lento));
    final aCriar = controlador().criar(celulaLida, pedido);
    controlador().cancelar();
    expect(estado(), isNull);

    lento.responder([fotossintese]);
    await aCriar;
    expect(estado(), isNull);
    expect(await repositorio.documentos(), isEmpty);
  });

  test('começar outra não apaga a primeira quando ela chega', () async {
    final lento = _GeradorLento();
    preparar(RepositorioEstudoLocal(gerador: lento));
    final primeira = controlador().criar(celulaLida, pedido);
    final segunda = controlador().criar(celulaLida, pedido);
    lento.responder([fotossintese]);
    await Future.wait([primeira, segunda]);
    final documentos = await repositorio.documentos();
    expect(documentos, hasLength(2));
    expect(documentos.map((d) => d.id).toSet(), hasLength(2));
    expect(estado(), isA<Pronta>());
  });

  test('cancelar depois de uma falha a caminho não mostra a falha', () async {
    final lento = _GeradorLento();
    preparar(RepositorioEstudoLocal(gerador: lento));
    final aCriar = controlador().criar(celulaLida, pedido);
    controlador().cancelar();
    lento.falhar();
    await aCriar;
    expect(estado(), isNull);
  });

  test('uma falha fica em Falhou; «Tentar outra vez» volta a pedir', () async {
    final gerador = GeradorFixo([fotossintese])..falha = Exception('rede');
    preparar(RepositorioEstudoLocal(gerador: gerador));
    await controlador().criar(celulaLida, pedido);
    expect(estado(), isA<Falhou>());

    await controlador().tentarOutraVez();
    expect(estado(), isA<Pronta>());
    expect(gerador.pedidos, hasLength(2));
  });

  test('sem perguntas: Falhou com SemPerguntas', () async {
    preparar(RepositorioEstudoLocal(gerador: GeradorFixo([])));
    await controlador().criar(celulaLida, pedido);
    expect((estado()! as Falhou).erro, isA<SemPerguntas>());
  });

  test('o progresso do servidor passa para o ecrã', () async {
    preparar(_ComProgresso(gerador: GeradorFixo([fotossintese])));
    final repo = repositorio as _ComProgresso;
    final aCriar = controlador().criar(celulaLida, pedido);
    repo.avancar(
      const ProgressoCriacao(
        paginasLidas: 3,
        paginas: 12,
        prontas: 4,
        perguntas: 10,
      ),
    );
    final progresso = (estado()! as ACriar).progresso!;
    expect((progresso.paginasLidas, progresso.prontas), (3, 4));

    repo.acabar();
    await aCriar;
    expect(estado(), isA<Pronta>());
  });

  test('a última escolha fica lembrada', () async {
    preparar(RepositorioEstudoLocal(gerador: GeradorFixo([])));
    expect(repositorio.ultimoPedido, isNull);
    await repositorio.lembrar(pedido);
    expect(repositorio.ultimoPedido?.quantidade, 10);
  });
}

/// Uma IA que só responde quando o teste manda.
class _GeradorLento implements GeradorPerguntas {
  final _resposta = Completer<PerguntasGeradas>();

  void responder(List<PerguntaGerada> perguntas) =>
      _resposta.complete(PerguntasGeradas(perguntas: perguntas));

  void falhar() => _resposta.completeError(Exception('rede'));

  @override
  Future<PerguntasGeradas> gerar(
    DocumentoLido documento,
    PedidoPerguntas pedido,
  ) => _resposta.future;

  @override
  Future<bool> corrigirAberta({
    required String pergunta,
    required String modelo,
    required String resposta,
  }) async => true;

  @override
  Future<List<bool>> ideiasDitas({
    required String pergunta,
    required List<String> ideias,
    required String resposta,
  }) async => [for (final _ in ideias) true];
}

/// Um repositório que diz o progresso, como fará o servidor.
class _ComProgresso extends RepositorioEstudoLocal {
  _ComProgresso({required super.gerador});

  void Function(ProgressoCriacao)? _aoAvancar;
  final _fim = Completer<void>();

  void avancar(ProgressoCriacao progresso) => _aoAvancar!(progresso);
  void acabar() => _fim.complete();

  @override
  Future<DocumentoEstudo> criar(
    DocumentoLido lido,
    PedidoPerguntas pedido, {
    void Function(ProgressoCriacao)? aoAvancar,
  }) async {
    _aoAvancar = aoAvancar;
    await _fim.future;
    return super.criar(lido, pedido);
  }
}
