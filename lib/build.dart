/// Builds the static site: every page as an HTML file, the stylesheet from
/// Tailwind, and the files of `web/`. `tool/build.dart` is the command.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:jaspr/server.dart';

import 'src/content.dart';
import 'src/demo.dart';
import 'src/errors.dart';
import 'src/site.dart';

export 'src/content.dart';
export 'src/demo.dart';
export 'src/errors.dart';
export 'src/loader.dart';
export 'src/releases.dart';
export 'src/site.dart';

/// The shadcn_jaspr files whose classes the stylesheet must hold: one for
/// each component that `site.dart` uses.
const shadcnSources = ['avatar.dart', 'badge.dart', 'button.dart', 'card.dart'];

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
/// [demos] holds the folder with the demo of a product, by the slug of the
/// product. The files go to `projects/<slug>/demo/`, one time for all
/// languages: there the demo replaces the page of the first language. A
/// product that is not in it has no demo yet.
///
/// A [release] build always builds. Where a part is missing, such as the
/// photo of a person, the page leaves it out. A build that is not a
/// release marks every page as a draft and shows a note for each missing
/// part.
Future<void> buildSite({
  required Directory root,
  required Directory assets,
  required Directory out,
  required SiteContent content,
  required bool release,
  Map<String, Directory> demos = const {},
  String tailwind = 'tailwindcss',
}) async {
  final draft = !release;
  demos.values.forEach(checkDemo);
  // Each language has its pages in its own folder: the root, or `es/`.
  // The host serves the nearest `404.html` above an unknown address, so a
  // wrong address below `/es/` gets the Spanish page.
  final files = <String, String>{};
  for (final site in content.all) {
    final folder = site.base.isEmpty ? '' : '${site.base.substring(1)}/';
    files['${folder}index.html'] = await renderPage(
      HomePage(site, draft: draft),
    );
    files['${folder}404.html'] = await renderPage(
      NotFoundPage(site, draft: draft),
    );
    files['${folder}vision/index.html'] = await renderPage(
      VisionPage(site, draft: draft),
    );
    if (site.updates case final updates?) {
      files['${folder}updates/index.html'] = await renderPage(
        UpdatesPage(site, draft: draft),
      );
      for (final update in updates.items) {
        files['$folder${update.path}/index.html'] = await renderPage(
          UpdatePage(site, update, draft: draft),
        );
      }
    }
    files['${folder}projects/index.html'] = await renderPage(
      ProjectsPage(site, draft: draft),
    );
    for (final product in site.sites) {
      final pages = productPages(
        site,
        product,
        draft: draft,
        demo: demos.containsKey(product.slug),
      );
      for (final MapEntry(key: path, value: page) in pages.entries) {
        files['$folder$path/index.html'] = await renderPage(page);
      }
    }
    for (final page in site.pages) {
      files['$folder${page.path}/index.html'] = await renderPage(
        TextPage(site, page, draft: draft),
      );
    }
  }
  if (out.existsSync()) out.deleteSync(recursive: true);
  out.createSync(recursive: true);
  void copy(Directory from, String prefix) {
    for (final entity in from.listSync(recursive: true)) {
      if (entity is! File) continue;
      final relative = entity.path.substring(from.path.length + 1);
      if (files.containsKey('$prefix$relative')) {
        throw BuildException(
          'web/$relative has the same address as a page. Remove the file.',
        );
      }
      final target = File('${out.path}/$prefix$relative');
      target.parent.createSync(recursive: true);
      entity.copySync(target.path);
    }
  }

  copy(assets, '');
  // Keep the site's single first-party script. Only the Amanuensis page
  // starts its player, and only when the sample approaches the viewport.
  if (files.containsKey('projects/amanuensis/index.html')) {
    final source = Directory('${root.path}/scripts/amanuensis');
    final script = File('${out.path}/theme.js');
    script.writeAsStringSync(
      [
        '\n(function () {',
        r'if (!/^\/(es\/)?projects\/amanuensis\/?$/.test(location.pathname)) return;',
        for (final name in ['timeline', 'demo'])
          File('${source.path}/$name.js').readAsStringSync(),
        '})();\n',
      ].join('\n'),
      mode: FileMode.append,
    );
  }
  for (final MapEntry(key: slug, value: demo) in demos.entries) {
    copy(demo, 'projects/$slug/demo/');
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
