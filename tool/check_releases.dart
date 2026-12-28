// Compares the Atode changelog entries of the site with the CHANGELOG files
// of an Atode checkout:
//
//   mise run atode:releases -- <folder of the checkout>
//
// Exit 0 when each entry is correct, 1 when one is wrong, 2 for wrong
// arguments. A release that the site does not have is listed, and is not
// an error.
import 'dart:io';

import 'package:nakamadevs_site/build.dart';

const _changelogs = {
  'chrome-extension': 'apps/chrome_extension',
  'web': 'apps/web',
  'desktop': 'apps/desktop',
  'mobile': 'apps/mobile',
  'alfred': 'apps/alfred_workflow',
  'cli': 'packages/atode_cli',
};

void main(List<String> arguments) {
  if (arguments.length != 1 || !Directory(arguments.first).existsSync()) {
    stderr.writeln(
      'check_releases.dart: give the folder of an Atode checkout.',
    );
    exit(2);
  }
  final content = loadContent(Directory('content'), assets: Directory('web'));
  final site = content.sites.singleWhere((site) => site.slug == 'atode');
  final result = compareReleases(site.releases, {
    for (final MapEntry(key: platform, value: folder) in _changelogs.entries)
      platform: File('${arguments.first}/$folder/CHANGELOG.md')
          .readAsStringSync(),
  });
  for (final line in result.wrong) {
    stderr.writeln('Wrong: $line');
  }
  for (final line in result.missing) {
    stdout.writeln('Not on the site: $line');
  }
  if (result.wrong.isEmpty) {
    stdout.writeln('${site.releases.length} entries are correct.');
  }
  exit(result.wrong.isEmpty ? 0 : 1);
}
