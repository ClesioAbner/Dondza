import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:dondza/features/progresso/domain/mapa_mocambique.dart';
import 'package:dondza/features/progresso/domain/viagem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MapaMocambique', () {
    late MapaMocambique mapa;

    setUpAll(() {
      final texto = File('assets/data/mundo/mapa_mocambique.json')
          .readAsStringSync();
      mapa = MapaMocambique.fromJson(jsonDecode(texto) as Map<String, Object?>);
    });

    test('lê as 10 províncias, todas dentro do desenho de 279×452', () {
      expect(mapa.provincias, hasLength(10));
      for (final MapEntry(:key, :value) in mapa.provincias.entries) {
        final caixa = value.getBounds();
        expect(caixa.isEmpty, isFalse, reason: key);
        expect(caixa.left, greaterThanOrEqualTo(0), reason: key);
        expect(caixa.right, lessThanOrEqualTo(mapa.largura + 0.5), reason: key);
        expect(caixa.bottom, lessThanOrEqualTo(mapa.altura + 0.5), reason: key);
      }
    });

    test('cada paragem da viagem tem a sua província e o seu ponto', () {
      for (final paragem in rotaMocambique) {
        expect(mapa.provincias, contains(paragem.provincia));
        expect(mapa.cidades, contains(paragem.cidade));
      }
    });

    test('cada cidade está dentro da sua província', () {
      for (final paragem in rotaMocambique) {
        final ponto = mapa.cidades[paragem.cidade]!;
        final provincia = mapa.provincias[paragem.provincia]!;
        // Algumas capitais ficam na costa: um pouco para dentro basta.
        final dentro = [
          ponto,
          ponto.translate(-3, 0),
          ponto.translate(0, -3),
          ponto.translate(-3, -3),
        ].any(provincia.contains);
        expect(dentro, isTrue, reason: paragem.cidade);
      }
    });

    test('o caminho SVG: M, L e Z, com e sem espaços', () {
      final quadrado = MapaMocambique.caminho('M0 0L10 0L10 10L0 10Z');
      expect(quadrado.getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
      expect(quadrado.contains(const Offset(5, 5)), isTrue);
      final dois = MapaMocambique.caminho('M0 0L4 0L4 4ZM10 10L14 10L14 14Z');
      expect(dois.getBounds(), const Rect.fromLTRB(0, 0, 14, 14));
    });
  });
}
