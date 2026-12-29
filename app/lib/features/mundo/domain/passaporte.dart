import 'lugar.dart';

/// Um carimbo do passaporte: o id, o nome de cima e se já foi ganho.
class CarimboPassaporte {
  const CarimboPassaporte({
    required this.id,
    required this.nome,
    required this.ganho,
  });

  final String id;
  final String nome;
  final bool ganho;
}

/// O passaporte (`9-passaporte-…`): Moçambique tem 11 carimbos, um por
/// província (a cidade de Maputo à parte); o Mundo, um por país, ganho na
/// Volta ao mundo ou no Duelo de bandeiras. Um carimbo ganho duas vezes
/// conta uma.
class Passaporte {
  const Passaporte({required this.carimbos, required this.paises});

  /// Os carimbos ganhos, pela ordem em que se ganharam.
  final Set<String> carimbos;

  /// Os países das bandeiras da app: o código e o nome.
  final Map<String, String> paises;

  /// As 11 de Moçambique, pela ordem da viagem (de Maputo ao Niassa).
  List<CarimboPassaporte> get provincias => [
    for (final provincia in Carimbos.provincias)
      CarimboPassaporte(
        id: Carimbos.daProvincia(provincia),
        nome: provincia,
        ganho: carimbos.contains(Carimbos.daProvincia(provincia)),
      ),
  ];

  int get provinciasGanhas => provincias.where((c) => c.ganho).length;

  /// Os países ganhos, pela ordem em que se ganharam.
  List<CarimboPassaporte> get paisesGanhos => [
    for (final id in carimbos)
      if (!Carimbos.deMocambique(id))
        CarimboPassaporte(id: id, nome: nomeDoPais(id), ganho: true),
  ];

  /// Os países que se podem ganhar: os das bandeiras da app e os dos
  /// lugares, sem Moçambique. Conta-se, não se escreve.
  int get totalPaises => {
    ...paises.keys,
    ...Carimbos.paisesDosLugares,
  }.where((codigo) => codigo != _codigoMocambique).length;

  static const _codigoMocambique = 'mz';

  /// O nome de um país: o dos lugares («Egipto»), o das bandeiras, ou o
  /// código, se não houver nenhum.
  String nomeDoPais(String codigo) =>
      Carimbos.nomeDoPais(codigo) ?? paises[codigo] ?? codigo.toUpperCase();
}
