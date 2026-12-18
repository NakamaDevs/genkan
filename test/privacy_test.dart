import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

import 'support.dart';

/// NAK-1456: the privacy page of the site, in each language.
///
/// The page states facts about the site. These tests keep the facts equal
/// to the files that make them true: the contact address, the one stored
/// value of `web/theme.js`, and the address of the Atode policy.
void main() {
  final real = loadReal();
  final themeKey = RegExp(r"localStorage\.getItem\('([^']+)'\)")
      .firstMatch(File('web/theme.js').readAsStringSync())!
      .group(1)!;
  const atodePolicy = 'https://atode.nakamadevs.com/privacy';

  ContentPage privacyOf(SiteContent content) =>
      content.pages.singleWhere((page) => page.path == 'privacy');

  String prefix(SiteContent content) =>
      content.locale == defaultLocale ? '' : '${content.locale}/';

  for (final content in real.all) {
    group('NAK-1456 (${content.locale})', () {
      test('the site has a privacy page at /${prefix(content)}privacy/', () {
        expect(privacyOf(content).title, isNotEmpty);
      });

      test('the page names the contact address of the site', () {
        final address = content.contact.address!;
        expect(address, startsWith('mailto:'));
        expect(
          privacyOf(content).html,
          contains(address.substring('mailto:'.length)),
        );
      });

      test('the page names the one value that the site stores', () {
        expect(privacyOf(content).html, contains('<code>$themeKey</code>'));
      });

      test('the page links to the Atode privacy policy', () {
        expect(privacyOf(content).html, contains('href="$atodePolicy"'));
      });

      test('the footer links to the privacy page', () {
        expect(
          content.home.links.values,
          contains('https://nakamadevs.com/${prefix(content)}privacy/'),
        );
      });
    });
  }

  test('NAK-1456: a release build writes the page in each language', () async {
    final temp = Directory.systemTemp.createTempSync('genkan-privacy-');
    addTearDown(() => temp.deleteSync(recursive: true));
    await buildSite(
      root: Directory.current,
      assets: Directory('web'),
      out: temp,
      content: real,
      release: true,
      tailwind: 'tailwindcss',
    );
    for (final name in ['privacy/index.html', 'es/privacy/index.html']) {
      final html = File('${temp.path}/$name').readAsStringSync();
      expect(html, contains('href="$atodePolicy"'), reason: name);
      expect(html, isNot(contains('<form')), reason: name);
    }
  });
}
