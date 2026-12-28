// Builds the site from content/ into build/site. `--release` makes the
// public site: no draft banner, and each missing part left out. The
// command prints the open items of the content. They never stop a build.
import 'dart:io';

import 'package:nakamadevs_site/build.dart';

Future<void> main(List<String> arguments) async {
  final unknown = arguments.where((argument) => argument != '--release');
  if (unknown.isNotEmpty) {
    stderr.writeln(
      'build.dart: unknown argument "${unknown.first}". Use no argument, or --release.',
    );
    exit(2);
  }
  final release = arguments.contains('--release');
  final out = Directory('build/site');
  final assets = Directory('web');
  try {
    final content = loadContent(Directory('content'), assets: assets);
    final demos = <String, Directory>{};
    for (final site in content.sites) {
      final file = File('pins/${site.slug}-demo.yaml');
      if (!file.existsSync()) continue;
      final pin = DemoPin.read(file, repository: site.product.url);
      if (pin == null) continue;
      demos[site.slug] = await fetchDemo(pin, work: Directory('build/demo'));
    }
    await buildSite(
      root: Directory.current,
      assets: assets,
      out: out,
      content: content,
      release: release,
      demos: demos,
    );
    stdout.writeln(
      'Built the ${release ? 'release' : 'draft'} site in ${out.path}',
    );
    for (final site in content.sites) {
      if (!demos.containsKey(site.slug)) {
        stdout.writeln('Open: pins/${site.slug}-demo.yaml has no demo.');
      }
    }
    for (final item in content.openItems) {
      stdout.writeln('Open: $item');
    }
  } on ContentException catch (error) {
    stderr.writeln(error);
    exit(1);
  } on BuildException catch (error) {
    stderr.writeln(error);
    exit(1);
  }
  // Jaspr keeps the process alive, so end it here.
  exit(0);
}
