import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late SiteContent real;
  late SiteContent complete;
  late String draft;
  late String release;
  late String realRelease;
  late String about;
  late String notFound;

  setUpAll(() async {
    real = loadReal();
    complete = loadFixture();
    draft = await renderPage(HomePage(real, draft: true));
    release = await renderPage(HomePage(complete, draft: false));
    realRelease = await renderPage(HomePage(real, draft: false));
    about = await renderPage(
      TextPage(complete, complete.pages.last, draft: false),
    );
    notFound = await renderPage(NotFoundPage(complete, draft: false));
  });

  test('SITE-AC1: the home page is one HTML document with one h1', () {
    expect(draft, startsWith('<!DOCTYPE html>'));
    expect(draft, contains('<html lang="en">'));
    expect('<h1'.allMatches(draft), hasLength(1));
    expect(draft, contains(real.home.headline));
    expect(draft, contains('<title>${real.home.title}</title>'));
  });

  test('SITE-AC2: the page has the five parts, and the menu links to four', () {
    for (final id in ['top', 'services', 'work', 'team', 'contact']) {
      expect(draft, contains('id="$id"'), reason: id);
    }
    for (final id in ['services', 'work', 'team', 'contact']) {
      expect(draft, contains('href="/#$id"'), reason: id);
    }
  });

  test('SITE-AC3: every service shows its title and text', () {
    expect(real.services.items, hasLength(4));
    for (final service in real.services.items) {
      expect(draft, contains(service.title));
      // The first words of the text, without the HTML around them.
      expect(
        draft,
        contains(
          service.html.replaceAll(RegExp('<[^>]+>'), '').split('\n').first,
        ),
      );
    }
  });

  test('SITE-AC4: every product shows its name with a link to its page', () {
    for (final product in real.work.items) {
      expect(draft, contains('href="${product.url}"'));
      expect(draft, contains(product.title));
    }
  });

  test('the Atode card opens the local page in both languages', () async {
    final spanish = real.translations.single;
    final spanishHome = await renderPage(HomePage(spanish, draft: false));
    for (final (html, route) in [
      (realRelease, '/atode/'),
      (spanishHome, '/es/atode/'),
    ]) {
      final menu = html.split('<nav')[1].split('</nav>').first;
      final work = html.split('id="work"').last.split('</section>').first;
      expect(work, contains('href="$route"'));
      expect(menu, isNot(contains('href="$route"')));
    }
  });

  test('SITE-AC5: each person has a card with a photo', () {
    expect('data-test="person"'.allMatches(draft), hasLength(2));
    expect(draft, contains('Kei'));
    expect(draft, contains('Lecks'));
    expect(draft, contains('src="team/kei.webp"'));
    expect(draft, contains('src="team/hector.webp"'));
    expect(draft, contains('alt="Portrait of Kei"'));
  });

  test(
    'SITE-AC5: a card shows the initials while the photo is missing',
    () async {
      final site = copyFixture();
      addTearDown(() => site.deleteSync(recursive: true));
      final file = File('${site.path}/content/_team/ada.md');
      file.writeAsStringSync(
        file.readAsStringSync().replaceFirst('photo: team/ada.svg\n', ''),
      );
      final page = await renderPage(HomePage(loadIn(site), draft: false));
      expect(page, contains('data-slot="avatar-fallback"'));
      expect(page, isNot(contains('data-slot="avatar-image"')));
    },
  );

  test('SITE-AC5: a person with a photo, a bio, and links shows them', () {
    expect(release, contains('src="team/ada.svg"'));
    expect(release, contains('alt="Portrait of Ada Example"'));
    expect(release, contains('href="https://github.com/ada-example"'));
    expect(release, contains('Engineer'));
    expect(release, contains('<p>Writes tests.</p>'));
  });

  test('SITE-AC7: a release page leaves each missing part out', () {
    expect(real.openItems, isNotEmpty);
    expect('data-test="person"'.allMatches(realRelease), hasLength(2));
    expect(realRelease, contains('Lecks'));
    for (final note in [
      'Role to come',
      'A short bio comes here.',
      'Contact address to come',
      'data-test="contact-missing"',
      'data-test="draft"',
    ]) {
      expect(realRelease, isNot(contains(note)), reason: note);
    }
    expect(draft, contains('Role to come'));
    expect(draft, contains('A short bio comes here.'));
  });

  test('SITE-AC20: the stylesheet and the icon have absolute addresses', () {
    for (final page in [draft, release, about, notFound]) {
      expect(page, contains('href="/styles.css"'));
      expect(page, contains('href="/favicon.svg"'));
    }
  });

  test('SITE-AC21: the footer shows the links of index.md, in order', () {
    for (final page in [release, about, notFound]) {
      final foot = page.substring(page.indexOf('<footer'));
      final code = foot.indexOf('href="https://code.site.example/studio"');
      final chat = foot.indexOf('href="https://chat.site.example/join"');
      expect(code, greaterThan(0));
      expect(chat, greaterThan(code));
      expect(foot, contains('>Code</a>'));
      expect(foot, contains('>Chat</a>'));
    }
    final foot = realRelease.substring(realRelease.indexOf('<footer'));
    final order = [
      'https://github.com/NakamaDevs',
      'https://x.com/nakamadevs',
      'https://discord.com/invite/',
    ].map((address) => foot.indexOf('href="$address')).toList();
    expect(order.first, greaterThan(0));
    expect(order, orderedEquals([...order]..sort()));
  });

  test(
    'SITE-AC22: the community part shows its image, text, and button',
    () async {
      expect(release, contains('id="community"'));
      expect(release, contains('Talk with us'));
      expect(release, contains('<p>We answer in the open.</p>'));
      expect(release, contains('src="/community.svg"'));
      expect(release, contains('>Join the chat</a>'));

      final site = copyFixture();
      addTearDown(() => site.deleteSync(recursive: true));
      final file = File('${site.path}/content/_community/index.md');
      file.writeAsStringSync(
        file.readAsStringSync().replaceFirst(
          'address: https://chat.site.example/join\n',
          '',
        ),
      );
      final missing = loadIn(site);
      final missingDraft = await renderPage(HomePage(missing, draft: true));
      final missingRelease = await renderPage(HomePage(missing, draft: false));
      expect(missingDraft, contains('data-test="community-missing"'));
      expect(missingRelease, contains('id="community"'));
      expect(missingRelease, isNot(contains('data-test="community-missing"')));
      expect(missingRelease, isNot(contains('>Join the chat</a>')));

      file.deleteSync();
      final none = await renderPage(HomePage(loadIn(site), draft: false));
      expect(none, isNot(contains('id="community"')));
    },
  );

  test('SITE-AC23: each page names the icons and the link preview image', () {
    for (final page in [draft, release, about, notFound]) {
      expect(page, contains('href="/favicon.ico"'));
      expect(
        page,
        contains('<link href="/apple-touch-icon.png" rel="apple-touch-icon"/>'),
      );
      expect(
        page,
        contains(
          '<meta property="og:image" content="https://nakamadevs.com/og-image.png"/>',
        ),
      );
      expect(
        page,
        contains('<meta name="twitter:card" content="summary_large_image"/>'),
      );
    }
    expect(
      release,
      contains('<meta property="og:title" content="Example Studio"/>'),
    );
  });

  test('SITE-AC24: the top bar shows the ND mark as a drawing in the page', () {
    for (final page in [draft, release, about, notFound]) {
      final bar = page.substring(
        page.indexOf('<header'),
        page.indexOf('</header>'),
      );
      expect(bar, contains('<svg'));
      expect(bar, contains('fill="currentColor"'));
      expect(bar, isNot(contains('仲')));
    }
  });

  test('SITE-AC6: the contact button shows only with an address', () async {
    final site = copyFixture();
    addTearDown(() => site.deleteSync(recursive: true));
    final file = File('${site.path}/content/_contact/index.md');
    file.writeAsStringSync(
      file.readAsStringSync().replaceFirst(
        'address: mailto:hello@site.example\n',
        '',
      ),
    );
    final missing = loadIn(site);
    final missingDraft = await renderPage(HomePage(missing, draft: true));
    final missingRelease = await renderPage(HomePage(missing, draft: false));
    expect(missingDraft, contains('data-test="contact-missing"'));
    expect(missingDraft, isNot(contains('mailto:')));
    expect(missingRelease, isNot(contains('data-test="contact-missing"')));
    expect(missingRelease, isNot(contains('mailto:')));
    expect(realRelease, contains('href="mailto:hello@nakamadevs.com"'));
    expect(release, contains('href="mailto:hello@site.example"'));
    expect(release, contains('Send a message'));
    expect(release, isNot(contains('data-test="contact-missing"')));
  });

  test('SITE-AC8: a draft page says so and asks not to be indexed', () {
    expect(draft, contains('data-test="draft"'));
    expect(
      draft,
      contains('<meta name="robots" content="noindex, nofollow"/>'),
    );
    expect(release, isNot(contains('data-test="draft"')));
    expect(release, isNot(contains('name="robots"')));
  });

  test('SITE-AC9: the pages use the shadcn components', () {
    for (final slot in [
      'card',
      'card-header',
      'card-content',
      'badge',
      'avatar',
      'button',
    ]) {
      expect(draft, contains('data-slot="$slot"'), reason: slot);
    }
  });

  test('SITE-AC10: the pages load one own script and nothing from another '
      'host', () {
    for (final page in [draft, release, about, notFound]) {
      // The one script is the file of the color switch. No script text is
      // in the page.
      expect(
        RegExp('<script[^>]*>[^<]*').allMatches(page).map((m) => m.group(0)),
        ['<script src="/theme.js">'],
      );
      expect(page, isNot(contains('<iframe')));
      // Files that the browser loads by itself: stylesheets, icons, images.
      // A link to the page in another language is not a file to load.
      final loaded = RegExp(
        r'<(?:link|img|script)\b[^>]*?(?:href|src)="([^"]*)"[^>]*>',
      ).allMatches(page).where((m) => !m.group(0)!.contains('rel="alternate"'));
      expect(loaded, isNotEmpty);
      for (final match in loaded) {
        expect(match.group(1), isNot(contains('//')), reason: match.group(0));
      }
    }
  });

  group('SITE-AC25: the site in Spanish', () {
    late SiteContent spanish;
    late String home;
    setUpAll(() async {
      spanish = real.translations.single;
      home = await renderPage(HomePage(spanish, draft: false));
    });

    test('the Spanish home page has Spanish texts and words', () {
      expect(spanish.locale, 'es');
      expect(home, contains('<html lang="es">'));
      expect(home, contains(spanish.home.headline));
      expect(home, contains('Ver nuestro trabajo'));
      expect(home, contains('alt="Retrato de Kei"'));
      expect(home, isNot(contains('See our work')));
      expect(spanish.work.items, hasLength(real.work.items.length));
      expect(spanish.services.items, hasLength(real.services.items.length));
    });

    test('the links of a Spanish page stay in Spanish', () {
      for (final id in ['services', 'work', 'team', 'contact']) {
        expect(home, contains('href="/es/#$id"'), reason: id);
      }
      expect(home, isNot(contains('href="/#')));
    });

    test('each page links to itself in the other language', () {
      expect(realRelease, contains('data-test="language" hreflang="es"'));
      expect(
        RegExp('<a [^>]*data-test="language"[^>]*href="([^"]*)"')
            .firstMatch(realRelease)!
            .group(1),
        '/es/',
      );
      expect(
        RegExp('<a [^>]*data-test="language"[^>]*href="([^"]*)"')
            .firstMatch(home)!
            .group(1),
        '/',
      );
      for (final page in [realRelease, home]) {
        expect(page, contains('hreflang="en" href="https://nakamadevs.com/"'));
        expect(
          page,
          contains('hreflang="es" href="https://nakamadevs.com/es/"'),
        );
      }
    });

    test('content with no language folder has no language link', () {
      expect(complete.translations, isEmpty);
      expect(release, isNot(contains('data-test="language"')));
      expect(release, isNot(contains('rel="alternate"')));
    });

    test('a page that only one language has links to the other home', () async {
      final site = copyFixture();
      addTearDown(() => site.deleteSync(recursive: true));
      // The Spanish site: every file but the pages of their own.
      for (final entity in Directory(
        '${site.path}/content',
      ).listSync(recursive: true)) {
        if (entity is! File) continue;
        final relative = entity.path.substring('${site.path}/content/'.length);
        if (relative.startsWith('about') || relative.startsWith('legal')) {
          continue;
        }
        File('${site.path}/content/es/$relative')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(entity.readAsStringSync());
      }
      final content = loadIn(site);
      final page = await renderPage(
        TextPage(content, content.pages.last, draft: false),
      );
      expect(
        RegExp('<a [^>]*data-test="language"[^>]*href="([^"]*)"')
            .firstMatch(page)!
            .group(1),
        '/es/',
      );
      expect(page, isNot(contains('rel="alternate"')));
      final notFoundEs = await renderPage(
        NotFoundPage(content.translations.single, draft: false),
      );
      expect(notFoundEs, contains('href="/es/"'));
      expect(notFoundEs, contains('Ir a la página de inicio'));
    });
  });

  test('SITE-AC26: each page has the color switch', () {
    for (final page in [draft, release, about, notFound]) {
      expect('data-theme-toggle'.allMatches(page), hasLength(1));
      expect(page, contains('data-variant="ghost"'));
      expect(page, contains('Change between light and dark colors'));
    }
  });

  test(
    'SITE-AC11: the not-found page shows the text of 404.md and is not indexed',
    () {
      expect(notFound, contains('Nothing here'));
      expect(notFound, contains('<a href="/">home page</a>'));
      expect(notFound, contains('<base href="/"/>'));
      expect(notFound, contains('<meta name="robots" content="noindex"/>'));
    },
  );

  test(
    'SITE-AC18: a page of its own shows its title, description, and text',
    () {
      expect(about, contains('<title>About us | NakamaDevs</title>'));
      expect(
        about,
        contains('<meta name="description" content="Who we are."/>'),
      );
      expect('<h1'.allMatches(about), hasLength(1));
      expect(about, contains('<h2 id="a-heading">A heading</h2>'));
    },
  );

  test('SITE-AC19: the menu comes from the metadata', () {
    for (final page in [release, about, notFound]) {
      // The `nav` of each part, of each page that has one, and of the contact part.
      expect(page, contains('>Services</a>'));
      expect(page, contains('>People</a>'));
      expect(page, contains('href="/about/"'));
      expect(page, contains('>About</a>'));
      expect(page, contains('>Talk</a>'));
      // The privacy page has no `nav`.
      expect(page, isNot(contains('href="/legal/privacy/"')));
    }
  });
}
