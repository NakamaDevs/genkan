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
Directory copyFixture() => _copy({'': fixture});

/// A copy of the real content and pictures, to change one file in it.
Directory copyReal() =>
    _copy({'content/': Directory('content'), 'web/': Directory('web')});

Directory _copy(Map<String, Directory> folders) {
  final target = Directory.systemTemp.createTempSync('genkan-content-');
  for (final MapEntry(key: prefix, value: folder) in folders.entries) {
    for (final entity in folder.listSync(recursive: true)) {
      if (entity is! File) continue;
      final copy = File(
        '${target.path}/$prefix${entity.path.substring(folder.path.length + 1)}',
      );
      copy.parent.createSync(recursive: true);
      entity.copySync(copy.path);
    }
  }
  return target;
}

/// What is wrong with the files that a page loads by itself. Empty when the
/// page keeps SITE-AC10: one script, `/theme.js`, no other host, and no
/// iframe but a demo of this site in a `<template>`.
List<String> loadProblems(String page) => [
  for (final match in RegExp('<script[^>]*>[^<]*').allMatches(page))
    if (match[0] != '<script src="/theme.js">') match[0]!,
  if (page
      .replaceAll(RegExp('<template>.*?</template>', dotAll: true), '')
      .contains('<iframe'))
    'an iframe outside a template',
  for (final match in RegExp('<iframe[^>]*>').allMatches(page))
    if (!RegExp(r' src="/projects/[a-z0-9-]+/demo/["?#]').hasMatch(match[0]!))
      match[0]!,
  for (final match in RegExp(
    r'<(?:link|img|script)\b[^>]*?(?:href|src)="([^"]*)"[^>]*>',
  ).allMatches(page))
    if (!match[0]!.contains('rel="alternate"') && match[1]!.contains('//'))
      match[0]!,
];
