import 'lugar.dart';

/// O que se sabe da Volta ao mundo de uma pessoa: os lugares e as zonas,
/// pela ordem da viagem, as perguntas que já acertou e os carimbos.
///
/// - Um lugar fica feito com as suas 6 perguntas certas.
/// - Uma zona dá o carimbo quando todas as perguntas de todos os lugares
///   dela estão certas (Maputo: 5 lugares, 30 perguntas). Só uma vez.
/// - Nada fica bloqueado: [aSeguir] só diz qual é o próximo da ordem.
///
/// Com servidor, é ele quem decide a partir das respostas guardadas; a app
/// mostra o resultado logo.
class VoltaAoMundo {
  VoltaAoMundo({
    required List<Lugar> lugares,
    required List<Zona> zonas,
    this.certas = const {},
    this.carimbos = const {},
  }) : lugares = [...lugares]..sort(_porOrdem),
       zonas = [
         for (final zona in [...zonas]..sort((a, b) => a.ordem - b.ordem))
           // Uma zona sem lugares (em produção, por rever) não aparece.
           if (lugares.any((l) => l.zona == zona.nome)) zona,
       ];

  /// Moçambique primeiro, depois África, Europa, Ásia e América; em cada
  /// uma, pela `ordem`.
  final List<Lugar> lugares;

  /// Pela `ordem` do ficheiro.
  final List<Zona> zonas;

  /// Os ids das perguntas já certas (`ponte-1`).
  final Set<String> certas;

  /// Os carimbos ganhos: o id da zona e o dia.
  final Map<String, DateTime> carimbos;

  static int _porOrdem(Lugar a, Lugar b) {
    final etapa = a.etapa.index.compareTo(b.etapa.index);
    return etapa != 0 ? etapa : a.ordem.compareTo(b.ordem);
  }

  /// O primeiro da ordem que ainda não foi feito; `null` no fim da viagem.
  Lugar? get aSeguir {
    for (final lugar in lugares) {
      if (!feito(lugar)) return lugar;
    }
    return null;
  }

  bool get completa => aSeguir == null;

  Lugar? lugar(String id) {
    for (final lugar in lugares) {
      if (lugar.id == id) return lugar;
    }
    return null;
  }

  Zona? zona(String id) {
    for (final zona in zonas) {
      if (zona.id == id) return zona;
    }
    return null;
  }

  /// A zona de [lugar].
  Zona? zonaDe(Lugar lugar) {
    for (final zona in zonas) {
      if (zona.nome == lugar.zona) return zona;
    }
    return null;
  }

  /// As de Moçambique ou as do resto do mundo.
  List<Zona> zonasEm({required bool mocambique}) => [
    for (final zona in zonas)
      if (zona.emMocambique == mocambique) zona,
  ];

  /// Os lugares de [zona], pela ordem da viagem.
  List<Lugar> lugaresDa(Zona zona) => [
    for (final lugar in lugares)
      if (lugar.zona == zona.nome) lugar,
  ];

  List<Lugar> daEtapa(Etapa etapa) => [
    for (final lugar in lugares)
      if (lugar.etapa == etapa) lugar,
  ];

  int feitosEm(Etapa etapa) => daEtapa(etapa).where(feito).length;

  /// As perguntas de [lugar] já certas.
  int certasDe(Lugar lugar) =>
      lugar.perguntas.where((p) => certas.contains(p.id)).length;

  /// As perguntas de [lugar] que ainda faltam, pela ordem.
  List<PerguntaLugar> faltamDe(Lugar lugar) => [
    for (final p in lugar.perguntas)
      if (!certas.contains(p.id)) p,
  ];

  bool feito(Lugar lugar) =>
      lugar.perguntas.isNotEmpty && faltamDe(lugar).isEmpty;

  int feitosNa(Zona zona) => lugaresDa(zona).where(feito).length;

  /// Os lugares de [zona] por fazer.
  int lugaresPorFazer(Zona zona) => lugaresDa(zona).length - feitosNa(zona);

  /// As perguntas de [zona], contadas dos lugares.
  int perguntasDa(Zona zona) =>
      lugaresDa(zona).fold(0, (soma, l) => soma + l.perguntas.length);

  int certasNa(Zona zona) =>
      lugaresDa(zona).fold(0, (soma, l) => soma + certasDe(l));

  /// O primeiro por fazer de [zona], pela ordem.
  Lugar? aSeguirNa(Zona zona) {
    for (final lugar in lugaresDa(zona)) {
      if (!feito(lugar)) return lugar;
    }
    return null;
  }

  bool carimbada(Zona zona) => carimbos.containsKey(zona.id);

  /// A etapa do cartão grande da entrada: a do lugar a seguir (ou a
  /// última, com a viagem feita).
  Etapa get etapaAtual => aSeguir?.etapa ?? Etapa.values.last;

  /// Depois de acertar [pergunta]: fica certa para sempre. Se com ela a
  /// zona ficar toda certa, ganha o carimbo (no dia [agora]), uma só vez.
  ({VoltaAoMundo volta, Zona? carimbo}) comCerta(
    String pergunta,
    DateTime agora,
  ) {
    if (certas.contains(pergunta)) return (volta: this, carimbo: null);
    final novas = {...certas, pergunta};
    final comEla = VoltaAoMundo(
      lugares: lugares,
      zonas: zonas,
      certas: novas,
      carimbos: carimbos,
    );
    Zona? ganha;
    for (final zona in zonas) {
      final lugaresZona = comEla.lugaresDa(zona);
      if (comEla.carimbada(zona) ||
          lugaresZona.isEmpty ||
          !lugaresZona.every(comEla.feito)) {
        continue;
      }
      ganha = zona;
    }
    if (ganha == null) return (volta: comEla, carimbo: null);
    return (
      volta: VoltaAoMundo(
        lugares: lugares,
        zonas: zonas,
        certas: novas,
        carimbos: {...carimbos, ganha.id: agora},
      ),
      carimbo: ganha,
    );
  }
}
