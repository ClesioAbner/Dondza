import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:dondza/core/relogio.dart';
import 'package:dondza/features/mundo/controlador_lugar.dart';
import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/mundo/data/repositorio_mundo.dart';
import 'package:dondza/features/mundo/domain/arrumar_nomes.dart';
import 'package:dondza/features/mundo/domain/dicas.dart';
import 'package:dondza/features/mundo/domain/lugar.dart';
import 'package:dondza/features/mundo/domain/marcas.dart';
import 'package:dondza/features/mundo/domain/sessao_lugar.dart';
import 'package:dondza/features/mundo/domain/volta.dart';
import 'package:dondza/features/mundo/widgets/carimbo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_mundo.dart';
import '../support/pacote_por_rever.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final dia = DateTime(2026, 12, 30);
  VoltaAoMundo nova({Set<String> certas = const {}}) =>
      VoltaAoMundo(lugares: lugaresTeste, zonas: zonasTeste, certas: certas);

  group('os dados', () {
    test('34 lugares em 8 zonas, 6 perguntas cada', () {
      final volta = VoltaAoMundo(
        lugares: lugaresTeste.reversed.toList(),
        zonas: zonasTeste.reversed.toList(),
      );
      expect(volta.lugares, hasLength(34));
      expect(volta.zonas.map((z) => z.id), [
        'maputo',
        'sul',
        'centro',
        'norte',
        'africa',
        'europa',
        'asia',
        'america',
      ]);
      expect(volta.aSeguir!.id, 'ponte');
      for (final lugar in volta.lugares) {
        expect(lugar.perguntas, hasLength(6), reason: lugar.id);
      }
      final ids = [
        for (final l in lugaresTeste) ...l.perguntas.map((p) => p.id),
      ];
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('as perguntas de cada zona batem com o ficheiro', () {
      final volta = nova();
      for (final zona in volta.zonas) {
        expect(volta.perguntasDa(zona), zona.perguntas, reason: zona.id);
        expect(
          volta.lugaresDa(zona).map((l) => l.id),
          zona.lugares,
          reason: zona.id,
        );
      }
    });

    test('cada pergunta tem o que o seu tipo pede', () {
      final provincias = {
        'Maputo',
        'Gaza',
        'Inhambane',
        'Sofala',
        'Manica',
        'Tete',
        'Zambézia',
        'Nampula',
        'Cabo Delgado',
        'Niassa',
      };
      for (final lugar in lugaresTeste) {
        for (final p in lugar.perguntas) {
          final imagens = [?p.imagem, ...p.imagens];
          expect(imagens, isNotEmpty, reason: p.id);
          for (final i in imagens) {
            expect(
              File('assets/img/${i.foto}').existsSync(),
              isTrue,
              reason: '${p.id}: ${i.ficheiro}',
            );
          }
          expect(p.dica, isNotEmpty, reason: p.id);
          switch (p.tipo) {
            case TipoPerguntaLugar.mapa:
              expect(provincias, contains(p.provincia), reason: p.id);
            case TipoPerguntaLugar.escolhe || TipoPerguntaLugar.compara:
              expect(p.certa, inInclusiveRange(0, p.imagens.length - 1));
            case TipoPerguntaLugar.bandeira:
              expect(p.certa, inInclusiveRange(0, p.bandeiras.length - 1));
              for (final b in p.bandeiras) {
                expect(
                  File('assets/img/fl_${b.codigo}.svg').existsSync(),
                  isTrue,
                );
              }
            case TipoPerguntaLugar.perto || TipoPerguntaLugar.facto:
              expect(p.certa, inInclusiveRange(0, p.opcoes.length - 1));
          }
        }
      }
    });

    test('nas «perto», o nome do lugar não está no título', () {
      for (final lugar in lugaresTeste) {
        for (final p in lugar.perguntas.where(
          (p) => p.tipo == TipoPerguntaLugar.perto,
        )) {
          expect(p.pergunta, isNot(contains(lugar.nome)), reason: p.id);
        }
      }
    });

    test('o crédito só se escreve com CC BY e CC BY-SA', () {
      expect(pedeCredito('Jcornelius, CC BY-SA 4.0'), isTrue);
      expect(pedeCredito('Rosino, CC BY 2.0'), isTrue);
      expect(pedeCredito('CC0'), isFalse);
      expect(pedeCredito('Magnific'), isFalse);
      expect(pedeCredito('Domínio público'), isFalse);
    });

    test('«de Maputo», «do Sul», «da Europa»; «Agora o Sul»', () {
      Zona z(String id) => zonasTeste.firstWhere((z) => z.id == id);
      expect(z('maputo').comDe, 'de Maputo');
      expect(z('sul').comDe, 'do Sul');
      expect(z('africa').comDe, 'de África');
      expect(z('europa').comDe, 'da Europa');
      expect(z('sul').comArtigo, 'o Sul');
      expect(z('asia').comArtigo, 'a Ásia');
      expect(z('norte').baixo, 'Moçambique');
      expect(z('america').baixo, 'Volta ao mundo');
    });

    test('o dia do carimbo', () {
      expect(diaDoCarimbo(dia), '30 DEZ 2026');
      expect(diaDoCarimbo(DateTime(2027, 3, 4)), '4 MAR 2027');
    });
  });

  group('o carimbo da zona', () {
    test('fazer só a Ponte não dá carimbo', () {
      var volta = nova();
      for (final p in perguntasDe('ponte')) {
        final r = volta.comCerta(p.id, dia);
        expect(r.carimbo, isNull);
        volta = r.volta;
      }
      expect(volta.feito(volta.lugar('ponte')!), isTrue);
      expect(volta.carimbos, isEmpty);
    });

    test('29 de 30 em Maputo não dão; a 30.ª dá, uma só vez', () {
      final maputo = certasDe(lugaresDaZona('maputo')).toList();
      expect(maputo, hasLength(30));
      var volta = nova(certas: maputo.take(29).toSet());
      final zona = volta.zona('maputo')!;
      expect(volta.certasNa(zona), 29);
      expect(volta.carimbos, isEmpty);

      final r = volta.comCerta(maputo.last, dia);
      expect(r.carimbo?.id, 'maputo');
      volta = r.volta;
      expect(volta.carimbos, {'maputo': dia});

      // A mesma outra vez, ou outra zona, não volta a dar o de Maputo.
      expect(volta.comCerta(maputo.last, dia).carimbo, isNull);
      final sul = perguntasDe('ponta_ouro').first.id;
      expect(volta.comCerta(sul, dia).carimbo, isNull);
    });

    test('nada fica bloqueado: o a seguir é o primeiro por fazer', () {
      final volta = nova(certas: certasDe({'catedral'}));
      expect(volta.aSeguir!.id, 'ponte');
      expect(volta.aSeguirNa(volta.zona('maputo')!)!.id, 'ponte');
      expect(volta.lugaresPorFazer(volta.zona('maputo')!), 4);
    });
  });

  group('as perguntas de um lugar', () {
    /// O que é a resposta certa, seja qual for a ordem.
    String certaDe(PerguntaLugar p) => switch (p.tipo) {
      TipoPerguntaLugar.mapa => p.provincia!,
      TipoPerguntaLugar.escolhe ||
      TipoPerguntaLugar.compara => p.imagens[p.certa].ficheiro,
      TipoPerguntaLugar.bandeira => p.bandeiras[p.certa].codigo,
      _ => p.opcoes[p.certa],
    };

    ProviderContainer contentor() {
      final c = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(() => dia),
          repositorioMundoProvider.overrideWithValue(
            RepositorioMundoLocal(null, null, false),
          ),
          sorteMundoProvider.overrideWithValue(Random(1)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    /// Responde à de agora: bem ou mal.
    Future<void> responder(
      ProviderContainer c,
      String id, {
      required bool certa,
    }) async {
      final notifier = c.read(controladorLugarProvider(id).notifier);
      final p = c.read(controladorLugarProvider(id)).value!.sessao.atual;
      if (p.noMapa) {
        notifier.escolherProvincia(
          certa
              ? p.provincia!
              : 'Niassa' == p.provincia
              ? 'Gaza'
              : 'Niassa',
        );
      } else {
        notifier.escolher(certa ? p.certa : (p.certa + 1) % p.numeroRespostas);
      }
      await notifier.confirmar();
      notifier.seguinte();
    }

    test(
      'falhar duas, sair a meio e voltar: só aparecem as que faltam',
      () async {
        final c = contentor();
        final sub = c.listen(controladorLugarProvider('ponte'), (_, _) {});
        await c.read(controladorLugarProvider('ponte').future);
        final todas = perguntasDe('ponte');
        await responder(c, 'ponte', certa: true);
        await responder(c, 'ponte', certa: false);
        await responder(c, 'ponte', certa: false);
        await responder(c, 'ponte', certa: true);
        // Sai a meio: as certas ficaram.
        sub.close();
        await Future<void>.delayed(Duration.zero);

        final volta = c.read(voltaProvider).value!;
        expect(volta.certasDe(volta.lugar('ponte')!), 2);
        final outra = await c.read(controladorLugarProvider('ponte').future);
        expect(outra.sessao.perguntas.map((p) => p.id), [
          todas[1].id,
          todas[2].id,
          todas[4].id,
          todas[5].id,
        ]);
      },
    );

    test(
      'as erradas voltam no fim, baralhadas, até estarem todas certas',
      () async {
        final c = contentor();
        c.listen(controladorLugarProvider('catedral'), (_, _) {});
        await c.read(controladorLugarProvider('catedral').future);
        for (var i = 0; i < 6; i++) {
          await responder(c, 'catedral', certa: i != 1 && i != 4);
        }
        var sessao = c.read(controladorLugarProvider('catedral')).value!.sessao;
        expect(sessao.fase, FaseLugar.faltam);
        final erradas = [...sessao.erradas];
        expect(erradas, hasLength(2));

        c.read(controladorLugarProvider('catedral').notifier).outraVez();
        sessao = c.read(controladorLugarProvider('catedral')).value!.sessao;
        expect(sessao.fase, FaseLugar.pergunta);
        expect(sessao.perguntas.map((p) => p.id), erradas.map((p) => p.id));
        for (final (i, p) in sessao.perguntas.indexed) {
          // A certa segue a resposta, esteja onde estiver.
          expect(certaDe(p), certaDe(erradas[i]));
        }

        await responder(c, 'catedral', certa: true);
        await responder(c, 'catedral', certa: true);
        sessao = c.read(controladorLugarProvider('catedral')).value!.sessao;
        expect(sessao.fase, FaseLugar.feito);
        final volta = c.read(voltaProvider).value!;
        expect(volta.feito(volta.lugar('catedral')!), isTrue);
      },
    );

    test('um lugar feito volta às 6, sem mudar nada', () async {
      final repo = RepositorioMundoLocal(null, null, false);
      await repo.guardarProgresso((
        certas: certasDe({'ponte'}),
        carimbos: const {},
      ));
      final c = ProviderContainer(
        overrides: [repositorioMundoProvider.overrideWithValue(repo)],
      );
      addTearDown(c.dispose);
      final estado = await c.read(controladorLugarProvider('ponte').future);
      expect(estado.sessao.revisao, isTrue);
      expect(estado.sessao.total, 6);
    });

    test('a última pergunta da zona traz o carimbo', () async {
      final c = ProviderContainer(
        overrides: comVolta(
          certas: certasDe(lugaresDaZona('maputo')).skip(1).toSet(),
        ),
      );
      addTearDown(c.dispose);
      c.listen(controladorLugarProvider('ponte'), (_, _) {});
      final estado = await c.read(controladorLugarProvider('ponte').future);
      expect(estado.sessao.total, 1);
      await responder(c, 'ponte', certa: true);
      final fim = c.read(controladorLugarProvider('ponte')).value!;
      expect(fim.carimbo?.id, 'maputo');
      expect(fim.sessao.fase, FaseLugar.feito);
      expect(c.read(voltaProvider).value!.carimbos.keys, ['maputo']);
    });
  });

  group('dicas', () {
    ProviderContainer comRelogio(DateTime Function() agora) {
      final container = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(agora),
          repositorioMundoProvider.overrideWithValue(
            RepositorioMundoLocal(null, null, false),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('3 por dia; a mesma outra vez não gasta', () {
      final c = comRelogio(() => DateTime.utc(2026, 12, 29, 9));
      final dicas = c.read(dicasProvider.notifier);
      expect(dicas.pedir('ilha-1', 'a'), 'a');
      expect(dicas.pedir('ilha-1', 'a'), 'a');
      expect(c.read(dicasProvider).restantes, 2);
      expect(dicas.pedir('ilha-2', 'b'), 'b');
      expect(dicas.pedir('ilha-3', 'c'), 'c');
      expect(c.read(dicasProvider).restantes, 0);
      expect(dicas.pedir('ilha-4', 'd'), isNull);
      // A que já foi pedida ainda se vê.
      expect(dicas.pedir('ilha-2', 'b'), 'b');
    });

    test('voltam à meia-noite de Maputo (22h em UTC)', () {
      var agora = DateTime.utc(2026, 12, 29, 21, 59);
      final c = comRelogio(() => agora);
      final dicas = c.read(dicasProvider.notifier);
      for (final id in ['a-1', 'b-1', 'c-1']) {
        dicas.pedir(id, 'x');
      }
      expect(dicas.hoje.restantes, 0);

      agora = DateTime.utc(2026, 12, 29, 22);
      expect(dicas.hoje.restantes, DicasDoDia.porDia);
      expect(dicas.pedir('d-1', 'y'), 'y');
    });

    test('mudar a hora do telemóvel não muda o dia de Maputo', () {
      // O mesmo instante, visto com outro fuso: o mesmo dia em Maputo.
      final instante = DateTime.utc(2026, 12, 29, 23, 30);
      expect(DicasDoDia.diaEmMaputo(instante), '2026-12-30');
      expect(DicasDoDia.diaEmMaputo(instante.toLocal()), '2026-12-30');
      expect(
        DicasDoDia.diaEmMaputo(DateTime.utc(2026, 12, 29, 21, 59)),
        '2026-12-29',
      );
    });

    test('ficam guardadas', () async {
      final repo = RepositorioMundoLocal(null, null, false);
      final dicas = const DicasDoDia(dia: '2026-12-29').comDica('ilha-1', 'a');
      await repo.guardarDicas(dicas);
      expect(repo.dicas().pedidas, {'ilha-1': 'a'});
      expect(repo.dicas().dia, '2026-12-29');
    });
  });

  test('«de», «da», «do» e «dos»', () {
    expect(Carimbos.comDe('Nampula'), 'de Nampula');
    expect(Carimbos.comDe('Zambézia'), 'da Zambézia');
    expect(Carimbos.comDe('Niassa'), 'do Niassa');
    expect(Carimbos.comDe('Estados Unidos'), 'dos Estados Unidos');
  });

  test('o ponto no mapa segue a fórmula do PROMPT', () {
    final ilha = pontoNoMapa(40.73, -15.03);
    expect(ilha.dx, closeTo((40.73 - 30.2) * 26.18, 1e-9));
    expect(ilha.dy, closeTo((-10.45 + 15.03) * 27.53, 1e-9));
  });

  test('os nomes do mapa não se tapam', () {
    final pontos = [
      const Offset(100, 100),
      const Offset(104, 104),
      const Offset(108, 98),
      const Offset(96, 110),
    ];
    final nomes = arrumarNomes(
      pontos: pontos,
      tamanhos: List.filled(4, const Size(60, 24)),
      limites: const Rect.fromLTWH(0, 0, 300, 300),
    );
    for (var i = 0; i < nomes.length; i++) {
      for (var j = i + 1; j < nomes.length; j++) {
        expect(nomes[i].overlaps(nomes[j]), isFalse, reason: '$i e $j');
      }
      expect(
        const Rect.fromLTWH(0, 0, 300, 300).contains(nomes[i].center),
        isTrue,
      );
    }
  });

  test('o progresso fica guardado e só se mostram os revistos', () async {
    final repo = RepositorioMundoLocal(null, null, false);
    await repo.guardarProgresso((certas: {'ilha-1'}, carimbos: {'norte': dia}));
    expect(repo.progresso().certas, {'ilha-1'});
    expect(repo.progresso().carimbos, {'norte': dia});
    expect(repo.embarcou, isFalse);
    await repo.marcarEmbarque();
    expect(repo.embarcou, isTrue);
    // Em produção só aparecem os revistos: todos (o professor reviu-os)…
    expect(await RepositorioMundoLocal(null, null, true).lugares(), isNotEmpty);
    // …e nenhum, se ainda estivessem por rever.
    expect(
      await RepositorioMundoLocal(null, PacotePorRever(), true).lugares(),
      isEmpty,
    );
  });

  test('os quatro continentes têm contorno', () async {
    final continentes = await RepositorioMundoLocal(
      null,
      null,
      false,
    ).continentes();
    expect(
      continentes.keys,
      unorderedEquals(['africa', 'europa', 'asia', 'america']),
    );
  });
}
