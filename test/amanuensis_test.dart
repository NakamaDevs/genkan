import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  final site = loadReal();
  for (final content in [site, ...site.translations]) {
    final locale = content.locale;
    test(
      'NAK-1491: $locale card, guide, sample and privacy stay local',
      () async {
        final product = content.projects.items.singleWhere(
          (p) => p.slug == 'amanuensis',
        );
        final path = '${content.base}/projects/amanuensis/';
        expect(content.addressOf(product), path);
        final home = await renderPage(HomePage(content, draft: false));
        expect(home, contains('href="$path"'));
        final page = content.pages.singleWhere(
          (p) => p.path == 'projects/amanuensis',
        );
        final html = await renderPage(TextPage(content, page, draft: false));
        expect(loadProblems(html), isEmpty);
        expect(html, contains('hreflang="es"'));
        expect(html, contains('hreflang="en"'));
        expect(html, contains('href="/projects/amanuensis/amanu.css"'));
        expect(
          html,
          contains('src="/projects/amanuensis/estudio-$locale.png"'),
        );
        expect(html, contains('data-audio="/projects/amanuensis/$locale.wav"'));
        expect(html, isNot(contains('data:audio/')));
        expect(html, isNot(contains('file:///')));
        expect(html, isNot(contains('@@')));
        expect(
          html,
          contains(locale == 'es' ? 'Amanu escribe.' : 'Amanu writes.'),
        );
        expect(
          html,
          contains(locale == 'es' ? 'Transcribir audio' : 'Transcribe audio'),
        );
        expect(
          html,
          contains(locale == 'es' ? 'voces sintéticas' : 'synthetic voices'),
        );
        expect(html, contains('id="edit-guide"'));
        expect(html, contains('id="cancel-review"'));
        expect('<h1'.allMatches(html), hasLength(1));
        expect(
          '<details'.allMatches(html.split('id="steps"').last),
          hasLength(5),
        );
        for (final anchor in [
          'inicio',
          'funciones',
          'guias',
          'demo',
          'plataformas',
          'privacidad',
        ]) {
          expect(html, contains('id="$anchor"'));
          expect(html, contains('href="$path#$anchor"'));
        }
        for (final type in ['wav', 'txt', 'srt']) {
          expect(html, contains('data-file="$type"'));
        }
        for (final match in RegExp(
          r'"/projects/amanuensis/([^"#]+\.(png|css|svg|wav))',
        ).allMatches(html)) {
          expect(
            File('web/projects/amanuensis/${match[1]}').existsSync(),
            isTrue,
            reason: match[1],
          );
        }
      },
    );
  }
}
