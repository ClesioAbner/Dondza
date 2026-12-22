/// Caminhos das imagens em `assets/img/` (copiadas de `dondza-design`).
abstract final class DzImages {
  static const _dir = 'assets/img';

  /// Foto do ecrã de entrada (A06).
  static const splashPhoto = '$_dir/splash_laranja.jpg';

  /// Troféu do teste final de cada nível da trilha.
  static const trophy = '$_dir/ic_trofeu.png';

  /// Ícone de um tema (ex.: `cultura` → `ic_cultura.png`).
  static String category(String id) => '$_dir/ic_$id.png';

  /// Pose do Dondo (ex.: `boa` → `masc_boa.png`).
  static String mascot(String pose) => '$_dir/masc_$pose.png';
}
