import 'dart:io';

import 'package:nakamadevs_site/build.dart';

/// The synthetic site of the tests. Its people and addresses are not real.
final fixture = Directory('test/fixtures/complete');

SiteContent loadReal() =>
    loadContent(Directory('content'), assets: Directory('web'));

SiteContent loadFixture() => loadIn(fixture);

SiteContent loadIn(Directory site) => loadContent(
  Directory('${site.path}/content'),
  assets: Directory('${site.path}/web'),
);

/// A copy of the fixture in a new folder, to change one file in it.
Directory copyFixture() {
  final target = Directory.systemTemp.createTempSync('genkan-content-');
  for (final entity in fixture.listSync(recursive: true)) {
    if (entity is! File) continue;
    final copy = File(
      '${target.path}/${entity.path.substring(fixture.path.length + 1)}',
    );
    copy.parent.createSync(recursive: true);
    entity.copySync(copy.path);
  }
  return target;
}
