/// Caminhos das imagens em `assets/img/` (copiadas de `dondza-design`).
abstract final class Imagens {
  static const _dir = 'assets/img';

  /// Foto do ecrã de entrada (A06).
  static const splashPhoto = '$_dir/splash_laranja.jpg';

  /// Escudo da liga (R01).
  static const league = '$_dir/ic_liga.png';

  /// Espadas da batalha 1 contra 1 (J01).
  static const battle = '$_dir/ic_batalha.png';

  /// Sala ao vivo (J01).
  static const room = '$_dir/ic_sala.png';

  /// Pergunta do dia (J01).
  static const daily = '$_dir/ic_diario.png';

  /// Troféu do teste final de cada nível da trilha.
  static const trophy = '$_dir/ic_trofeu.png';

  /// Ícone de um tema (ex.: `cultura` → `ic_cultura.png`).
  static String category(String id) => '$_dir/ic_$id.png';

  /// Um ficheiro de `assets/img/` pelo nome (ex.: `ic_fisica.png`).
  static String file(String name) => '$_dir/$name';

  /// Foto de perfil de exemplo (ex.: `s_estudo` → `s_estudo.jpg`).
  static String photo(String name) => '$_dir/$name.jpg';

  /// Pose do Dondo (ex.: `boa` → `masc_boa.png`).
  static String mascot(String pose) => '$_dir/masc_$pose.png';
}
