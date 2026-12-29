import 'lugar.dart';

/// O que se sabe da Volta ao mundo de uma pessoa: todos os lugares, pela
/// ordem da viagem, os que já fez e os carimbos que ganhou.
///
/// Nada fica bloqueado: [aSeguir] só diz qual é o próximo da ordem.
class VoltaAoMundo {
  VoltaAoMundo({
    required List<Lugar> lugares,
    this.feitos = const {},
    this.carimbos = const {},
  }) : lugares = [...lugares]..sort(_porOrdem);

  /// Moçambique primeiro, depois África, Europa, Ásia e América; em cada
  /// uma, pela `ordem`.
  final List<Lugar> lugares;

  /// Os ids dos lugares com 3 certas ou mais.
  final Set<String> feitos;

  /// Os carimbos ganhos (aqui ou no Duelo de bandeiras).
  final Set<String> carimbos;

  /// Uma resposta com 3 certas ou mais dá o carimbo.
  static const certasParaCarimbo = 3;

  static int _porOrdem(Lugar a, Lugar b) {
    final etapa = a.etapa.index.compareTo(b.etapa.index);
    return etapa != 0 ? etapa : a.ordem.compareTo(b.ordem);
  }

  /// O primeiro da ordem que ainda não foi feito; `null` no fim da viagem.
  Lugar? get aSeguir {
    for (final lugar in lugares) {
      if (!feitos.contains(lugar.id)) return lugar;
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

  List<Lugar> daEtapa(Etapa etapa) => [
    for (final lugar in lugares)
      if (lugar.etapa == etapa) lugar,
  ];

  int feitosEm(Etapa etapa) => daEtapa(etapa).where(feito).length;

  bool feito(Lugar lugar) => feitos.contains(lugar.id);

  bool temCarimbo(String carimbo) => carimbos.contains(carimbo);

  /// A etapa do cartão grande da entrada: a do lugar a seguir (ou a
  /// última, com a viagem feita).
  Etapa get etapaAtual => aSeguir?.etapa ?? Etapa.values.last;

  /// Depois de responder: com [certas] suficientes, o lugar fica feito e o
  /// carimbo ganho (uma vez só, mesmo que se ganhe duas vezes).
  VoltaAoMundo comResultado(Lugar lugar, int certas) {
    if (certas < certasParaCarimbo) return this;
    return VoltaAoMundo(
      lugares: lugares,
      feitos: {...feitos, lugar.id},
      carimbos: {...carimbos, lugar.carimbo},
    );
  }

  /// Um carimbo ganho fora daqui (o país do Duelo de bandeiras).
  VoltaAoMundo comCarimbo(String carimbo) => VoltaAoMundo(
    lugares: lugares,
    feitos: feitos,
    carimbos: {...carimbos, carimbo},
  );
}
