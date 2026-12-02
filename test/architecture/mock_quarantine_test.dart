import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String? resolveLibImport(String fromFile, String uri) {
  if (uri.startsWith('package:pacepulse/')) {
    return 'lib/${uri.substring('package:pacepulse/'.length)}';
  }
  if (uri.contains(':')) return null;
  final resolved = Uri.file('/$fromFile').resolve(uri).path;
  return resolved.substring(1);
}

final _directive = RegExp(r'''^\s*(import|export)\s+['"]([^'"]+)['"]''');

Map<String, List<String>> _libImports() {
  final result = <String, List<String>>{};
  final root = Directory('lib');
  for (final entity in root.listSync(recursive: true)) {
    if (entity is! File ||
        !entity.path.endsWith('.dart') ||
        entity.path.endsWith('.g.dart')) {
      continue;
    }
    final targets = <String>[];
    for (final line in entity.readAsLinesSync()) {
      final match = _directive.firstMatch(line);
      if (match == null) continue;
      final target = resolveLibImport(entity.path, match.group(2)!);
      if (target != null) targets.add(target);
    }
    result[entity.path] = targets;
  }
  return result;
}

void main() {
  test('resolves package and relative imports', () {
    expect(
      resolveLibImport(
        'lib/features/home/x.dart',
        '../../mock/fixtures/a.dart',
      ),
      'lib/mock/fixtures/a.dart',
    );
    expect(
      resolveLibImport('lib/main.dart', 'package:pacepulse/mock/a.dart'),
      'lib/mock/a.dart',
    );
    expect(resolveLibImport('lib/main.dart', 'dart:async'), isNull);
    expect(
      resolveLibImport('lib/main.dart', 'package:flutter/material.dart'),
      isNull,
    );
  });

  test('only main.dart, lib/dev and lib/mock import lib/mock', () {
    final imports = _libImports();
    // Positive control: a scan that finds nothing would pass vacuously.
    expect(imports['lib/main.dart'], contains('lib/mock/mock_overrides.dart'));
    final violations = <String>[];
    imports.forEach((file, targets) {
      final allowed =
          file == 'lib/main.dart' ||
          file.startsWith('lib/dev/') ||
          file.startsWith('lib/mock/');
      if (allowed) return;
      for (final t in targets) {
        if (t.startsWith('lib/mock/')) violations.add('$file → $t');
      }
    });
    expect(violations, isEmpty);
  });

  test('lib/mock imports no presentation code', () {
    final violations = <String>[];
    _libImports().forEach((file, targets) {
      if (!file.startsWith('lib/mock/')) return;
      for (final t in targets) {
        if (t.contains('/presentation/')) violations.add('$file → $t');
      }
    });
    expect(violations, isEmpty);
  });
}
