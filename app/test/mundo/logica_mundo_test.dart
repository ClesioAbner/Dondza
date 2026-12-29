import 'dart:ui';

import 'package:dondza/core/relogio.dart';
import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/mundo/data/repositorio_mundo.dart';
import 'package:dondza/features/mundo/domain/arrumar_nomes.dart';
import 'package:dondza/features/mundo/domain/dicas.dart';
import 'package:dondza/features/mundo/domain/lugar.dart';
import 'package:dondza/features/mundo/domain/marcas.dart';
import 'package:dondza/features/mundo/domain/passaporte.dart';
import 'package:dondza/features/mundo/domain/volta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Lugar> lugares;

  setUpAll(() async {
    lugares = await RepositorioMundoLocal(null, null, false).lugares();
  });

  group('VoltaAoMundo', () {
    test('34 lugares: Moçambique primeiro, depois os continentes', () {
      final volta = VoltaAoMundo(lugares: lugares.reversed.toList());
      expect(volta.lugares, hasLength(34));
      expect(volta.daEtapa(Etapa.mocambique), hasLength(18));
      for (final etapa in Etapa.mundo) {
        expect(volta.daEtapa(etapa), hasLength(4));
      }
      expect(volta.aSeguir!.id, 'ponte');
      expect(volta.lugares[18].id, 'mesa');
    });

    test('2 certas não dão nada; 3 dão o lugar e o carimbo', () {
      final volta = VoltaAoMundo(lugares: lugares);
      final ilha = volta.lugar('ilha')!;
      expect(volta.comResultado(ilha, 2).feitos, isEmpty);

      final feita = volta.comResultado(ilha, 3);
      expect(feita.feitos, {'ilha'});
      expect(feita.carimbos, {'mz:Nampula'});
      // Nada fica bloqueado: o a seguir continua a ser o primeiro.
      expect(feita.aSeguir!.id, 'ponte');
    });

    test('um carimbo ganho duas vezes conta uma', () {
      final volta = VoltaAoMundo(lugares: lugares);
      final duas = volta
          .comResultado(volta.lugar('ponte')!, 5)
          .comResultado(volta.lugar('catedral')!, 4)
          .comCarimbo('mz:Maputo Cidade');
      expect(duas.carimbos, {'mz:Maputo Cidade'});
    });

    test('os países do mundo têm carimbo com o código da bandeira', () {
      final volta = VoltaAoMundo(lugares: lugares);
      expect(volta.lugar('zanzibar')!.carimbo, 'tz');
      expect(volta.lugar('petra')!.carimbo, 'jo');
      expect(volta.lugar('machu')!.carimbo, 'pe');
      for (final lugar in volta.lugares.where((l) => !l.emMocambique)) {
        expect(lugar.carimbo, isNot(contains(' ')), reason: lugar.id);
      }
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

  group('passaporte', () {
    const paises = {'mz': 'Moçambique', 'ke': 'Quénia', 'eg': 'Egito'};

    test('vazio: 11 províncias por ganhar e nenhum país', () {
      const p = Passaporte(carimbos: {}, paises: paises);
      expect(p.provincias, hasLength(11));
      expect(p.provinciasGanhas, 0);
      expect(p.paisesGanhos, isEmpty);
    });

    test('completo, e os países contam-se', () {
      final p = Passaporte(
        carimbos: {
          for (final provincia in Carimbos.provincias)
            Carimbos.daProvincia(provincia),
          'eg',
        },
        paises: paises,
      );
      expect(p.provinciasGanhas, 11);
      // As bandeiras sem Moçambique, mais os países dos lugares.
      expect(p.totalPaises, {'ke', 'eg', ...Carimbos.paisesDosLugares}.length);
      // O nome dos lugares ganha ao das bandeiras.
      expect(p.paisesGanhos.single.nome, 'Egipto');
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
    await repo.guardarProgresso(feitos: {'ilha'}, carimbos: {'mz:Nampula'});
    expect(repo.progresso().feitos, {'ilha'});
    expect(repo.progresso().carimbos, {'mz:Nampula'});
    expect(await RepositorioMundoLocal(null, null, true).lugares(), isEmpty);
  });
}
