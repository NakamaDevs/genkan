// Builds the site from content/ into build/site. `--release` refuses to
// build while the content has open items (drafts and missing parts).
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
    await buildSite(
      root: Directory.current,
      assets: assets,
      out: out,
      content: content,
      release: release,
    );
    stdout.writeln(
      'Built the ${release ? 'release' : 'draft'} site in ${out.path}',
    );
    for (final item in content.openItems) {
      stdout.writeln('Open: $item');
    }
  } on ContentException catch (error) {
    stderr.writeln(error);
    exit(1);
  } on OpenItemsException catch (error) {
    stderr.writeln(error);
    exit(1);
  } on BuildException catch (error) {
    stderr.writeln(error);
    exit(1);
  }
  // Jaspr keeps the process alive, so end it here.
  exit(0);
}
