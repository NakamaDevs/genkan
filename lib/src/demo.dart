/// The demo of a product: a web app from a release of the product, pinned
/// by its SHA-256. docs/specs/atode-site-v1.md gives the rules.
library;

import 'dart:io';

import 'package:yaml/yaml.dart';

import 'errors.dart';

/// One pinned demo, from `pins/<slug>-demo.yaml`.
class DemoPin {
  const DemoPin({
    required this.version,
    required this.url,
    required this.sha256,
  });

  final String version;
  final String url;
  final String sha256;

  /// Reads [file]. Null when its three values are empty: the demo does not
  /// exist yet. The address must be a release file of [repository].
  static DemoPin? read(File file, {required String repository}) {
    Never fail(String problem) =>
        throw BuildException('${file.path}: $problem');
    final yaml = loadYaml(file.readAsStringSync());
    if (yaml is! YamlMap) fail('the file must be `key: value` lines.');
    const keys = ['version', 'url', 'sha256'];
    for (final key in yaml.keys) {
      if (!keys.contains(key)) fail('unknown key `$key`.');
    }
    final values = [for (final key in keys) '${yaml[key] ?? ''}'.trim()];
    if (values.every((value) => value.isEmpty)) return null;
    if (values.any((value) => value.isEmpty)) {
      fail('give all three of `version`, `url`, and `sha256`, or none.');
    }
    final [version, url, sha256] = values;
    if (!url.startsWith('$repository/releases/download/')) {
      fail('`url` must start with $repository/releases/download/.');
    }
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256)) {
      fail('`sha256` must be 64 characters, 0 to 9 and a to f.');
    }
    return DemoPin(version: version, url: url, sha256: sha256);
  }
}

/// Downloads the ZIP of [pin] into [work], checks it, and unpacks it. Gives
/// the folder with the files of the demo.
Future<Directory> fetchDemo(DemoPin pin, {required Directory work}) async {
  final ProcessResult result;
  try {
    result = await Process.run('python', [
      'scripts/fetch_demo.py',
      pin.url,
      pin.sha256,
      work.path,
    ]);
  } on ProcessException catch (error) {
    throw BuildException(
      'Cannot start Python: ${error.message}. '
      'Run the build through mise, which installs it.',
    );
  }
  if (result.exitCode != 0) {
    throw BuildException(
      'The demo ${pin.version} is not usable: '
      '${(result.stderr as String).trim()}',
    );
  }
  return Directory('${work.path}/${pin.sha256}');
}

/// Stops the build when an HTML or CSS file in [demo] loads a file from
/// another host. A script can still call another host at run time: the tests
/// of the product cover that.
void checkDemo(Directory demo) {
  final html = RegExp(
    r'''<(?!a\b)[a-z][^>]*?\b(?:src|srcset|href|data|poster)\s*=\s*["']?\s*(?:https?:)?//''',
    caseSensitive: false,
  );
  final css = RegExp(
    r'''(?:url\(|@import)\s*["']?\s*(?:https?:)?//''',
    caseSensitive: false,
  );
  for (final entity in demo.listSync(recursive: true)) {
    if (entity is! File) continue;
    final isHtml = entity.path.endsWith('.html');
    if (!isHtml && !entity.path.endsWith('.css')) continue;
    final text = entity.readAsStringSync();
    if ((isHtml && html.hasMatch(text)) || css.hasMatch(text)) {
      throw BuildException(
        'The demo file ${entity.path.substring(demo.path.length + 1)} loads '
        'a file from another host.',
      );
    }
  }
}
