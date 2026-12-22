/// Valida o banco de perguntas em `assets/data/` (formato em SCHEMA.md).
///
/// Lê os ficheiros diretamente do disco: corre sem a app e aponta, de uma
/// vez, todos os problemas encontrados (ficheiro, id e motivo).
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _dataDir = 'assets/data';

/// Níveis e a sigla de cada um nos ids (ex.: `fis-med-l1-q1`).
const _levels = {'iniciante': 'ini', 'medio': 'med', 'dificil': 'dif'};

/// Limites de texto para caber nos ecrãs B10, B14 e B15.
const _maxPrompt = 140;
const _maxOption = 40;

const _questionsPerLesson = 5;
const _optionsCount = 4;

/// Quantas perguntas de cada tipo tem uma lição.
const _typeMix = {'multipla': 3, 'vf': 1, 'completar': 1};

/// Opções proibidas (regra 1 do SCHEMA.md).
final _lazyOption = RegExp(
  r'(todas|nenhuma) (as|das) (anteriores|opções)',
  caseSensitive: false,
);

typedef _Json = Map<String, Object?>;

_Json _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as _Json;

List<_Json> _list(Object? value) =>
    (value as List<Object?>? ?? const []).cast<_Json>();

/// Junta os problemas encontrados, cada um com o sítio onde está.
class _Problemas {
  final _found = <String>[];

  /// Regista [reason] em [where] se [ok] for falso.
  void check(bool ok, String where, String reason) {
    if (!ok) _found.add('$where: $reason');
  }

  void expectNone() => expect(_found, isEmpty, reason: _found.join('\n'));
}

bool _isText(Object? value) => value is String && value.trim().isNotEmpty;

void main() {
  final catalog = _readJson('$_dataDir/disciplinas.json');
  final disciplines = _list(catalog['disciplinas']);

  test('o catálogo tem disciplinas com ids, siglas e unidades válidas', () {
    final problems = _Problemas();
    final ids = <Object?>{};
    final codes = <Object?>{};

    for (final d in disciplines) {
      final where = 'disciplinas.json › ${d['id']}';
      problems
        ..check(_isText(d['id']) && ids.add(d['id']), where, 'id repetido')
        ..check(
          _isText(d['sigla']) && codes.add(d['sigla']),
          where,
          'sigla em falta ou repetida',
        )
        ..check(_isText(d['nome']), where, 'falta «nome»')
        ..check(_isText(d['descricao']), where, 'falta «descricao»')
        ..check(d['sinonimos'] is List, where, 'falta «sinonimos»');
      if (d['icone'] case final String icon) {
        problems.check(
          File('assets/img/$icon').existsSync(),
          where,
          'o ícone $icon não existe em assets/img',
        );
      }

      final levels = d['niveis'] as _Json? ?? const {};
      for (final level in _levels.keys) {
        final units = _list(levels[level]);
        final unitIds = <Object?>{};
        problems.check(units.isNotEmpty, where, '$level sem unidades');
        for (final unit in units) {
          problems
            ..check(
              _isText(unit['id']) && unitIds.add(unit['id']),
              '$where › $level',
              'unidade sem id ou repetida',
            )
            ..check(_isText(unit['nome']), '$where › $level', 'falta «nome»');
        }
      }
    }

    problems.expectNone();
  });

  // Ids únicos em todo o banco, não só dentro de cada ficheiro.
  final seenIds = <String, String>{};

  for (final d in disciplines) {
    final discipline = d['id']! as String;
    final code = d['sigla']! as String;
    final levels = d['niveis']! as _Json;

    for (final MapEntry(key: level, value: levelCode) in _levels.entries) {
      final path = '$_dataDir/perguntas/$discipline/$level.json';
      final units = {for (final u in _list(levels[level])) u['id']};

      test('perguntas/$discipline/$level.json está correto', () {
        expect(File(path).existsSync(), isTrue, reason: 'falta $path');
        final file = _readJson(path);
        final problems = _Problemas()
          ..check(file['disciplina'] == discipline, path, '«disciplina» errada')
          ..check(file['nivel'] == level, path, '«nivel» errado');

        final lessons = _list(file['licoes']);
        problems.check(lessons.isNotEmpty, path, 'não tem lições');
        final usedUnits = <Object?>{};

        for (final (l, lesson) in lessons.indexed) {
          final lessonId = '$code-$levelCode-l${l + 1}';
          final where = '$path › $lessonId';
          final questions = _list(lesson['perguntas']);
          usedUnits.add(lesson['unidade']);
          problems
            ..check(
              lesson['id'] == lessonId,
              where,
              'o id devia ser $lessonId (é ${lesson['id']})',
            )
            ..check(_isText(lesson['titulo']), where, 'falta «titulo»')
            ..check(
              units.contains(lesson['unidade']),
              where,
              'unidade «${lesson['unidade']}» não está em disciplinas.json',
            )
            ..check(
              questions.length == _questionsPerLesson,
              where,
              'tem ${questions.length} perguntas '
              '(devem ser $_questionsPerLesson)',
            );

          final mix = <String, int>{};
          for (final (q, question) in questions.indexed) {
            final id = '$lessonId-q${q + 1}';
            mix.update('${question['tipo']}', (n) => n + 1, ifAbsent: () => 1);
            _checkQuestion(question, id, problems, '$where › $id');
            if (seenIds[id] case final other?) {
              problems.check(false, where, 'id $id repetido (já em $other)');
            }
            seenIds[id] = path;
          }
          if (questions.length == _questionsPerLesson) {
            problems.check(
              mix.length == _typeMix.length &&
                  _typeMix.entries.every((e) => mix[e.key] == e.value),
              where,
              'tipos $mix (devem ser $_typeMix)',
            );
          }
        }

        for (final unit in units.difference(usedUnits)) {
          problems.check(false, path, 'a unidade «$unit» não tem lições');
        }
        problems.expectNone();
      });
    }
  }
}

/// Verifica uma pergunta: id, textos, limites, opções e resposta certa.
void _checkQuestion(
  _Json question,
  String expectedId,
  _Problemas problems,
  String where,
) {
  void check(bool ok, String reason) => problems.check(ok, where, reason);

  final prompt = question['enunciado'];
  check(
    question['id'] == expectedId,
    'o id devia ser $expectedId (é ${question['id']})',
  );
  check(_isText(prompt), 'falta o enunciado');
  if (prompt is String) {
    check(
      prompt.length <= _maxPrompt,
      'enunciado com ${prompt.length} caracteres (máx. $_maxPrompt)',
    );
  }
  check(_isText(question['explicacao']), 'falta a explicação');
  check(question['revisto'] is bool, 'falta «revisto» (true ou false)');

  switch (question['tipo']) {
    case 'vf':
      check(question['correta'] is bool, '«correta» deve ser true ou false');
      check(!question.containsKey('opcoes'), 'o V ou F não leva «opcoes»');

    case 'multipla' || 'completar':
      final options = [
        for (final o in question['opcoes'] as List<Object?>? ?? const [])
          '$o'.trim(),
      ];
      final answer = question['correta'];
      check(options.length == _optionsCount, 'deve ter $_optionsCount opções');
      check(options.toSet().length == options.length, 'há opções repetidas');
      check(
        answer is int && answer >= 0 && answer < options.length,
        '«correta» fora do intervalo (0 a ${options.length - 1})',
      );
      for (final option in options) {
        check(option.isNotEmpty, 'há uma opção vazia');
        check(!_lazyOption.hasMatch(option), 'opção proibida «$option»');
        check(
          option.length <= _maxOption,
          'opção «$option» com ${option.length} caracteres (máx. $_maxOption)',
        );
      }
      if (question['tipo'] == 'completar' && prompt is String) {
        check(
          '___'.allMatches(prompt).length == 1,
          'o completar deve ter um só espaço ___',
        );
      }

    default:
      check(false, 'tipo desconhecido «${question['tipo']}»');
  }
}
