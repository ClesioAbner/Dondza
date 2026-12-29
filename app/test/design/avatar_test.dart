import 'package:dondza/design/design.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Avatar.bichoDe', () {
    test('o mesmo id dá sempre o mesmo bicho', () {
      expect(Avatar.bichoDe('ana@gmail.com'), Avatar.bichoDe('ana@gmail.com'));
    });

    test('dá um dos seis bichos, e ids diferentes usam vários', () {
      final usados = {
        for (var i = 0; i < 60; i++) Avatar.bichoDe('aluno$i@gmail.com'),
      };
      expect(usados.length, Avatar.bichos.length);
      for (final bicho in usados) {
        expect(Avatar.bichos.map((b) => 'bichos/$b'), contains(bicho));
      }
    });

    test('um id vazio também tem bicho', () {
      expect(Avatar.bichoDe(''), 'bichos/${Avatar.bichos.first}');
    });
  });
}
