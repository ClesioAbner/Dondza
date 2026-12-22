/// Meta diária escolhida no A09 (minutos de jogo por dia).
enum MetaDiaria {
  tranquilo(5, 'Tranquilo', '1 lição por dia'),
  normal(10, 'Normal', '2 lições, o mais escolhido'),
  serio(15, 'Sério', '3 lições por dia'),
  intenso(20, 'Intenso', 'Para subir de liga');

  const MetaDiaria(this.minutes, this.title, this.detail);

  final int minutes;
  final String title;
  final String detail;

  /// Ex.: «10 min».
  String get label => '$minutes min';

  static MetaDiaria fromName(String? name) => MetaDiaria.values.firstWhere(
    (goal) => goal.name == name,
    orElse: () => MetaDiaria.normal,
  );
}
