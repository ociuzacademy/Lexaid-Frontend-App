import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the Clean Architecture rules by reading every import in lib/.
/// If you add a new layer or folder, update the rules here too.
const String _package = 'package:online_complaint_registration/';
const int _maxWidgetFileLines = 300;

final RegExp _directive =
    RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

class _DartFile {
  _DartFile(this.path, this.lines, this.imports);

  /// Path relative to lib/, with forward slashes (e.g. `features/a/b.dart`).
  final String path;
  final List<String> lines;
  final List<String> imports;

  String? get feature {
    final parts = path.split('/');
    return parts.first == 'features' && parts.length > 1 ? parts[1] : null;
  }

  bool isIn(String layer) => path.split('/').contains(layer);
}

List<_DartFile> _loadLibFiles() {
  final libDir = Directory('lib');
  return [
    for (final entity in libDir.listSync(recursive: true))
      if (entity is File && entity.path.endsWith('.dart'))
        () {
          final lines = entity.readAsLinesSync();
          final relative = entity.path
              .replaceAll(r'\', '/')
              .substring(libDir.path.length + 1);
          return _DartFile(relative, lines, [
            for (final line in lines)
              if (_directive.firstMatch(line) case final match?)
                match.group(1)!,
          ]);
        }(),
  ];
}

/// Collects "file → bad import" pairs so a failure lists every violation.
List<String> _violations(
  Iterable<_DartFile> files,
  bool Function(_DartFile file, String import) isForbidden,
) =>
    [
      for (final file in files)
        for (final import in file.imports)
          if (isForbidden(file, import)) '${file.path} → $import',
    ];

void main() {
  final files = _loadLibFiles();
  final features = files.where((f) => f.feature != null);

  test('sanity: lib/ was scanned', () {
    expect(files.length, greaterThan(50));
  });

  test('Rule 0: lib/ uses package imports only (no relative imports)', () {
    expect(
      _violations(
        files,
        (_, import) =>
            !import.startsWith('package:') && !import.startsWith('dart:'),
      ),
      isEmpty,
    );
  });

  test('Rule 1: domain/ is pure Dart', () {
    const allowedCore = {
      '${_package}core/error/failures.dart',
      '${_package}core/utils/result.dart',
      '${_package}core/usecase/usecase.dart',
    };
    expect(
      _violations(features.where((f) => f.isIn('domain')), (file, import) {
        if (import.startsWith('dart:')) return import == 'dart:ui';
        if (import == 'package:equatable/equatable.dart') return false;
        if (allowedCore.contains(import)) return false;
        final ownDomain = '${_package}features/${file.feature}/domain/';
        return !import.startsWith(ownDomain);
      }),
      isEmpty,
    );
  });

  test('Rule 2: presentation/ never imports data/, Dio or secure storage', () {
    expect(
      _violations(
        features.where((f) => f.isIn('presentation')),
        (_, import) =>
            import.contains('/data/') ||
            import.startsWith('package:dio/') ||
            import.startsWith('package:flutter_secure_storage/') ||
            import.startsWith('${_package}core/network/') ||
            import.startsWith('${_package}core/storage/'),
      ),
      isEmpty,
    );
  });

  test('Rule 3: data/ never imports presentation/ or Flutter', () {
    expect(
      _violations(
        features.where((f) => f.isIn('data')),
        (_, import) =>
            import.contains('/presentation/') ||
            import.startsWith('package:flutter/') ||
            import.startsWith('${_package}core/ui/') ||
            import.startsWith('${_package}core/theme/'),
      ),
      isEmpty,
    );
  });

  test('Rule 4: core/ never imports features/ or app/', () {
    expect(
      _violations(
        files.where((f) => f.path.startsWith('core/')),
        (_, import) =>
            import.startsWith('${_package}features/') ||
            import.startsWith('${_package}app/'),
      ),
      isEmpty,
    );
  });

  test('Rule 5: features never import app/ or get_it', () {
    expect(
      _violations(
        features,
        (_, import) =>
            import.startsWith('${_package}app/') ||
            import.startsWith('package:get_it/'),
      ),
      isEmpty,
    );
  });

  test('Rule 6: a feature never imports another feature', () {
    expect(
      _violations(features, (file, import) {
        if (!import.startsWith('${_package}features/')) return false;
        return !import.startsWith('${_package}features/${file.feature}/');
      }),
      isEmpty,
    );
  });

  test('Blocs never use try/catch (they fold Results)', () {
    final offenders = [
      for (final file in features.where((f) => f.path.contains('/bloc/')))
        if (file.lines.any((line) => RegExp(r'\btry\s*\{').hasMatch(line)))
          file.path,
    ];
    expect(offenders, isEmpty);
  });

  test('Widget and screen files stay under $_maxWidgetFileLines lines', () {
    final tooLong = [
      for (final file in features)
        if ((file.isIn('widgets') || file.isIn('screens')) &&
            file.lines.length > _maxWidgetFileLines)
          '${file.path} (${file.lines.length} lines)',
    ];
    expect(tooLong, isEmpty);
  });

  test('Only app/ and the entry points use the service locator', () {
    expect(
      _violations(
        files.where((f) => !f.path.startsWith('app/')),
        (_, import) => import.startsWith('package:get_it/'),
      ),
      isEmpty,
    );
  });

  test('Every server URL and API path lives only in core/network/json_url.dart',
      () {
    final urlOrApiPath = RegExp(r"""['"](?:https?://|/?userapp/)""");
    final offenders = [
      for (final file in files)
        if (file.path != 'core/network/json_url.dart')
          for (final (index, line) in file.lines.indexed)
            if (!line.trimLeft().startsWith('//') &&
                urlOrApiPath.hasMatch(line))
              '${file.path}:${index + 1}',
    ];
    expect(offenders, isEmpty);
  });
}
