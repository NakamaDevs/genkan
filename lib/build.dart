/// Builds the static site: every page as an HTML file, the stylesheet from
/// Tailwind, and the files of `web/`. `tool/build.dart` is the command.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:jaspr/server.dart';

import 'src/content.dart';
import 'src/site.dart';

export 'src/content.dart';
export 'src/loader.dart';
export 'src/site.dart';

/// The shadcn_jaspr files whose classes the stylesheet must hold: one for
/// each component that `site.dart` uses.
const shadcnSources = ['avatar.dart', 'badge.dart', 'card.dart'];

/// A release build was asked for while the content has open items.
class OpenItemsException implements Exception {
  OpenItemsException(this.items);

  final List<String> items;

  @override
  String toString() =>
      'The site is not ready for release. Open items:\n'
      '${items.map((item) => '- $item').join('\n')}';
}

/// A step of the build failed. The message says which and why.
class BuildException implements Exception {
  BuildException(this.message);

  final String message;

  @override
  String toString() => message;
}

bool _initialized = false;

/// Renders [page] to a complete HTML document.
Future<String> renderPage(Component page) async {
  if (!_initialized) {
    Jaspr.initializeApp();
    _initialized = true;
  }
  final response = await renderComponent(page);
  return utf8.decode(response.body);
}

/// Writes the site to [out], which it empties first.
///
/// [root] is the repository: it holds `lib/` and `styles/`, which the
/// stylesheet needs. [assets] is the folder whose files go to the site as
/// they are (`web/`). [content] comes from `loadContent`.
///
/// A [release] build throws [OpenItemsException] when [content] has open
/// items, and writes nothing. A build that is not a release marks every
/// page as a draft.
Future<void> buildSite({
  required Directory root,
  required Directory assets,
  required Directory out,
  required SiteContent content,
  required bool release,
  String tailwind = 'tailwindcss',
}) async {
  if (release && content.openItems.isNotEmpty) {
    throw OpenItemsException(content.openItems);
  }
  final draft = !release;
  final files = {
    'index.html': await renderPage(HomePage(content, draft: draft)),
    '404.html': await renderPage(NotFoundPage(content, draft: draft)),
    for (final page in content.pages)
      '${page.path}/index.html': await renderPage(
        TextPage(content, page, draft: draft),
      ),
  };
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync(recursive: true);
  for (final entity in assets.listSync(recursive: true)) {
    if (entity is! File) continue;
    final relative = entity.path.substring(assets.path.length + 1);
    if (files.containsKey(relative)) {
      throw BuildException(
        'web/$relative has the same address as a page. Remove the file.',
      );
    }
    final target = File('${out.path}/$relative');
    target.parent.createSync(recursive: true);
    entity.copySync(target.path);
  }
  for (final MapEntry(key: name, value: html) in files.entries) {
    final target = File('${out.path}/$name');
    target.parent.createSync(recursive: true);
    target.writeAsStringSync(html);
  }
  await _buildStylesheet(root: root, out: out, tailwind: tailwind);
}

/// Runs the Tailwind CLI over `styles/site.tw.css`, the site's own `lib/`,
/// and the [shadcnSources] of the shadcn_jaspr package.
Future<void> _buildStylesheet({
  required Directory root,
  required Directory out,
  required String tailwind,
}) async {
  final package = await Isolate.resolvePackageUri(
    Uri.parse('package:shadcn_jaspr/src/components/'),
  );
  if (package == null) {
    throw BuildException(
      'The shadcn_jaspr package is not resolved. Run `dart pub get`.',
    );
  }
  final work = Directory('${root.absolute.path}/build/tailwind')
    ..createSync(recursive: true);
  final input = File('${work.path}/input.css');
  input.writeAsStringSync(
    [
      '@import "${root.absolute.path}/styles/site.tw.css";',
      '@source "${root.absolute.path}/lib";',
      for (final source in shadcnSources)
        '@source "${package.resolve(source).toFilePath()}";',
      '',
    ].join('\n'),
  );
  final ProcessResult result;
  try {
    result = await Process.run(tailwind, [
      '--input',
      input.path,
      '--output',
      '${out.absolute.path}/styles.css',
      '--minify',
    ]);
  } on ProcessException catch (error) {
    throw BuildException(
      'Cannot start the Tailwind CLI "$tailwind": ${error.message}. '
      'Run the build through mise, which installs it.',
    );
  }
  if (result.exitCode != 0) {
    throw BuildException(
      'The Tailwind CLI failed (exit ${result.exitCode}):\n${result.stderr}',
    );
  }
}
