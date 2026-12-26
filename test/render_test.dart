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
  late String vision;
  late String visionDraft;
  late String visionReal;
  late String updates;
  late String article;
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
    vision = await renderPage(VisionPage(complete, draft: false));
    visionDraft = await renderPage(VisionPage(real, draft: true));
    visionReal = await renderPage(VisionPage(real, draft: false));
    updates = await renderPage(UpdatesPage(complete, draft: false));
    article = await renderPage(
      UpdatePage(complete, complete.updates!.items.first, draft: false),
    );
  });

  test('SITE-AC1: the home page is one HTML document with one h1', () {
    expect(draft, startsWith('<!DOCTYPE html>'));
    expect(draft, contains('<html lang="en">'));
    expect('<h1'.allMatches(draft), hasLength(1));
    expect(draft, contains(real.home.headline));
    expect(draft, contains('<title>${real.home.title}</title>'));
  });

  test('SITE-AC2: the page has its parts in order', () {
    expect(
      RegExp('<section[^>]* ?id="([^"]*)"').allMatches(draft).map((m) => m[1]),
      [
        'top',
        'announcement',
        'statement',
        'services',
        'projects',
        'team',
        'contact',
      ],
    );
    expect(
      _between(draft, 'id="statement"', '</section>'),
      contains(real.home.statement),
    );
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
    for (final product in real.projects.items) {
      expect(draft, contains('href="${real.addressOf(product)}"'));
      expect(draft, contains(product.title));
    }
  });

  test('SITE-AC5: each person has a card with a photo', () {
    expect('data-test="person"'.allMatches(visionDraft), hasLength(2));
    expect(visionDraft, contains('Kei'));
    expect(visionDraft, contains('Lecks'));
    expect(visionDraft, contains('src="team/kei.webp"'));
    expect(visionDraft, contains('src="team/hector.webp"'));
    expect(visionDraft, contains('alt="Portrait of Kei"'));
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
      final page = await renderPage(VisionPage(loadIn(site), draft: false));
      expect(page, contains('data-slot="avatar-fallback"'));
      expect(page, isNot(contains('data-slot="avatar-image"')));
    },
  );

  test('SITE-AC5: a person with a photo, a bio, and links shows them', () {
    expect(vision, contains('src="team/ada.svg"'));
    expect(vision, contains('alt="Portrait of Ada Example"'));
    expect(vision, contains('href="https://github.com/ada-example"'));
    expect(vision, contains('Engineer'));
    expect(vision, contains('<p>Writes tests.</p>'));
  });

  test('SITE-AC7: a release page leaves each missing part out', () {
    expect(real.openItems, isNotEmpty);
    expect('data-test="person"'.allMatches(visionReal), hasLength(2));
    expect(visionReal, contains('Lecks'));
    for (final note in [
      'Role to come',
      'A short bio comes here.',
      'Contact address to come',
      'data-test="contact-missing"',
      'data-test="draft"',
    ]) {
      expect(realRelease, isNot(contains(note)), reason: note);
      expect(visionReal, isNot(contains(note)), reason: note);
    }
    expect(visionDraft, contains('Role to come'));
    expect(visionDraft, contains('A short bio comes here.'));
  });

  test('SITE-AC43: the vision page has one column next to a tall picture', () {
    for (final page in [visionDraft, visionReal]) {
      final body = page.substring(page.indexOf('<main'));
      final column = body.indexOf('data-test="vision-text"');
      final team = body.indexOf('id="team"');
      final art = body.indexOf('data-test="vision-art"');
      expect(column, greaterThan(0));
      expect(team, greaterThan(column));
      expect(art, greaterThan(team));
      expect(body.substring(art), contains('/art/dusk-dark.svg'));
      // The renderer changes only the line breaks.
      String flat(String html) => html
          .replaceAll(RegExp('<[^>]*>'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ');
      expect(
        flat(body.substring(column, team)),
        contains(flat(real.vision.html).trim()),
      );
    }
    expect(real.openItems, contains('content/vision.md has `draft: true`.'));
  });

  test('SITE-AC20: the stylesheet and the icon have absolute addresses', () {
    for (final page in [
      draft,
      release,
      about,
      notFound,
      vision,
      updates,
      article,
    ]) {
      expect(page, contains('href="/styles.css"'));
      expect(page, contains('href="/favicon.svg"'));
    }
  });

  test('SITE-AC21: the footer shows the links of index.md, in order', () {
    for (final page in [release, about, notFound, vision, updates, article]) {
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
      expect(vision, contains('id="community"'));
      expect(vision, contains('Talk with us'));
      expect(vision, contains('<p>We answer in the open.</p>'));
      expect(vision, contains('src="/community.svg"'));
      expect(vision, contains('>Join the chat</a>'));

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
      final missingDraft = await renderPage(VisionPage(missing, draft: true));
      final missingRelease = await renderPage(
        VisionPage(missing, draft: false),
      );
      expect(missingDraft, contains('data-test="community-missing"'));
      expect(missingRelease, contains('id="community"'));
      expect(missingRelease, isNot(contains('data-test="community-missing"')));
      expect(missingRelease, isNot(contains('>Join the chat</a>')));

      file.deleteSync();
      final none = await renderPage(VisionPage(loadIn(site), draft: false));
      expect(none, isNot(contains('id="community"')));
    },
  );

  test('SITE-AC23: each page names the icons and the link preview image', () {
    for (final page in [
      draft,
      release,
      about,
      notFound,
      vision,
      updates,
      article,
    ]) {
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
    for (final page in [
      draft,
      release,
      about,
      notFound,
      vision,
      updates,
      article,
    ]) {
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
    for (final slot in ['card', 'card-content', 'badge', 'avatar', 'button']) {
      expect('$draft$visionDraft', contains('data-slot="$slot"'), reason: slot);
    }
  });

  test('SITE-AC10: the pages load one own script and nothing from another '
      'host', () {
    for (final page in [
      draft,
      release,
      about,
      notFound,
      vision,
      updates,
      article,
    ]) {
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
      expect(home, contains('Lee nuestra visión'));
      expect(home, isNot(contains('Read our vision')));
      expect(spanish.projects.items, hasLength(real.projects.items.length));
      expect(spanish.services.items, hasLength(real.services.items.length));
    });

    test('the links of a Spanish page stay in Spanish', () {
      for (final address in [
        'projects/',
        'vision/',
        'updates/',
        'vision/#team',
        '#contact',
      ]) {
        expect(home, contains('href="/es/$address"'), reason: address);
      }
      // Each link to the site itself, but the switch to English.
      final own = RegExp('<a [^>]*>')
          .allMatches(home)
          .map((m) => m[0]!)
          .where((tag) => tag.contains('href="/'))
          .where((tag) => !tag.contains('data-test="language"'));
      expect(own, isNotEmpty);
      for (final tag in own) {
        expect(tag, contains('href="/es/'));
      }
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
    for (final page in [
      draft,
      release,
      about,
      notFound,
      vision,
      updates,
      article,
    ]) {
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

  test('SITE-AC19: the menu has the same links on every page', () {
    for (final page in [release, about, notFound, vision, updates, article]) {
      final bar = _between(page, '<header', '</header>');
      // The menu shows two times: in the bar, and for a phone in a
      // disclosure that needs no script.
      for (final menu in [
        _between(bar, 'data-test="menu"', '</ul>'),
        _between(bar, '<details', '</details>'),
      ]) {
        expect(_links(menu), [
          ('/projects/', 'Things'),
          ('/vision/', 'Our plan'),
          ('/updates/', 'News'),
          ('/about/', 'About'),
        ]);
      }
      expect(bar, contains('<summary'));
      expect(bar, contains('href="/#contact"'));
      expect(bar, contains('>Talk</a>'));
      // The beliefs stay a part of the home page only.
      expect(bar, isNot(contains('#services')));
    }
  });

  test('SITE-AC35: the menu marks the current page', () {
    String? mark(String page, String address) =>
        RegExp('aria-current="([^"]*)"').firstMatch(
          RegExp('<a [^>]*>')
              .allMatches(_between(page, 'data-test="menu"', '</ul>'))
              .map((match) => match[0]!)
              .singleWhere((tag) => tag.contains('href="$address"')),
        )?[1];
    expect(mark(updates, '/updates/'), 'page');
    expect(mark(updates, '/vision/'), isNull);
    // An article is in the updates, and is not the page of the link.
    expect(mark(article, '/updates/'), 'true');
    expect(mark(vision, '/vision/'), 'page');
    expect(release, isNot(contains('aria-current')));
  });

  test(
    'SITE-AC36: the projects page shows each project with a picture',
    () async {
      final page = await renderPage(ProjectsPage(real, draft: false));
      expect('<h1'.allMatches(page), hasLength(1));
      final home = _between(realRelease, 'id="projects"', '</section>');
      for (final product in real.projects.items) {
        for (final part in [page, home]) {
          expect(part, contains('href="${real.addressOf(product)}"'));
          expect(
            part,
            anyOf(
              contains('src="/${product.icon}"'),
              contains('src="/${real.siteOf(product)?.picture.light}"'),
            ),
          );
        }
      }
    },
  );

  test('SITE-AC37: the announcement shows the product in its devices', () {
    final site = real.sites.single;
    final part = _between(realRelease, 'id="announcement"', '</section>');
    for (final picture in [site.picture, site.phone]) {
      expect(part, contains('src="/${picture.light}"'));
      expect(part, contains('src="/${picture.dark}"'));
      expect(part, contains('alt="${picture.alt}"'));
    }
  });

  test('SITE-AC38: the list and the article show the cover', () {
    for (final page in [updates, article]) {
      expect(page, contains('src="/community.svg"'));
      expect(page, contains('alt="A cover"'));
    }
  });

  test('SITE-AC39: nothing moves for a reader who asks for less motion', () {
    final css = File('styles/site.tw.css').readAsStringSync();
    const query = '@media (prefers-reduced-motion: no-preference) {';
    final start = css.indexOf(query);
    expect(start, isNonNegative);
    final end = css.indexOf('\n  }\n', start);
    final outside = css.replaceRange(start, end, '');
    expect(css, contains('animation:'));
    expect(outside, isNot(contains('animation:')));
    expect(outside, isNot(contains('transition:')));
  });

  test('SITE-AC41: the headings are quiet: no heavy weight, no giant size', () {
    for (final page in [release, about, notFound, vision, updates, article]) {
      for (final match in RegExp('<h[1-3][^>]*>').allMatches(page)) {
        expect(
          match[0],
          isNot(matches(RegExp('font-(bold|extrabold|black)|text-[789]xl'))),
        );
      }
    }
  });

  test('SITE-AC41: the headings of a Markdown text are quiet too', () {
    final css = File('styles/site.tw.css').readAsStringSync();
    final rules = RegExp(r'\.prose h\d \{([^}]*)\}').allMatches(css).toList();
    expect(rules, isNotEmpty);
    for (final rule in rules) {
      expect(rule[1], isNot(matches(RegExp('font-(bold|extrabold|black)'))));
    }
  });

  test('SITE-AC42: the first screen has two panels: the company and the '
      'product', () {
    final first = _between(
      realRelease,
      'data-test="first-screen"',
      'id="statement"',
    );
    expect('<section'.allMatches(first), hasLength(3));
    expect(first, contains('id="top"'));
    expect(first, contains('id="announcement"'));
    expect(first, contains('src="/${real.sites.single.picture.light}"'));
  });

  test('SITE-AC21: a footer link to a page of the site is a path', () async {
    final site = copyFixture();
    addTearDown(() => site.deleteSync(recursive: true));
    final file = File('${site.path}/content/index.md');
    file.writeAsStringSync(
      file.readAsStringSync().replaceFirst(
        'links:\n',
        'links:\n  Rules: /legal/privacy/\n',
      ),
    );
    final page = await renderPage(HomePage(loadIn(site), draft: false));
    final foot = _between(page, '<footer', '</footer>');
    expect(foot, matches(RegExp('<a [^>]*href="/legal/privacy/"[^>]*>Rules')));
  });

  test('SITE-AC27: a product with a page links to it, the others to their '
      'repository', () {
    final work = _between(release, 'id="projects"', '</section>');
    expect(work, contains('href="/projects/thing/"'));
    expect(work, isNot(contains('https://github.com/NakamaDevs/thing')));
    expect(work, contains('href="https://github.com/NakamaDevs/other"'));
  });

  test('SITE-AC28: the home page announces one product', () async {
    final part = _between(release, 'id="announcement"', '</section>');
    expect(part, contains('New'));
    expect(part, contains('Thing is here'));
    expect(part, contains('<p>It does things.</p>'));
    expect(part, contains('href="/projects/thing/"'));
    final hero = _between(release, 'id="top"', '</section>');
    expect(part, contains('>Meet Thing</a>'));
    // The product panel is next to the hero, so its button shows one time.
    expect(hero, isNot(contains('>Meet Thing</a>')));
    expect(hero, contains('href="/vision/"'));

    final site = copyFixture();
    addTearDown(() => site.deleteSync(recursive: true));
    File('${site.path}/content/_announcement/index.md').deleteSync();
    final none = await renderPage(HomePage(loadIn(site), draft: false));
    expect(none, isNot(contains('id="announcement"')));
    expect(
      _between(none, 'id="top"', '</section>'),
      contains('href="/projects/"'),
    );
  });

  test('SITE-AC29: the vision page shows the plan and the team', () {
    expect(vision, contains('<title>Our plan | NakamaDevs</title>'));
    expect('<h1'.allMatches(vision), hasLength(1));
    expect(vision, contains('<p>We go <strong>far</strong>.</p>'));
    expect(vision, contains('id="team"'));
    expect(
      _between(release, 'id="top"', '</section>'),
      contains('href="/vision/"'),
    );
    final team = _between(release, 'id="team"', '</section>');
    expect(team, contains('href="/vision/#team"'));
    expect(team, contains('Ada Example'));
  });

  test('SITE-AC30: the updates page lists the articles, the newest first', () {
    expect('<h1'.allMatches(updates), hasLength(1));
    expect(updates, contains('News title'));
    final second = updates.indexOf('href="/updates/second-news/"');
    final first = updates.indexOf('href="/updates/first-news/"');
    expect(second, greaterThan(0));
    expect(first, greaterThan(second));
    expect(updates, contains('The first article.'));
    expect(updates, contains('Ada Example'));
    expect(updates, matches(RegExp('<time [^>]*datetime="2026-01-05"')));
  });

  test('SITE-AC31: an article shows its date, author, and text, and links to '
      'the previous one', () async {
    expect(article, contains('<title>Second news | NakamaDevs</title>'));
    expect('<h1'.allMatches(article), hasLength(1));
    expect(article, contains('March 10, 2026'));
    expect(article, contains('Ada Example'));
    expect(article, contains('<p>The second text.</p>'));
    final body = _between(article, '<main', '</main>');
    expect(body, contains('Previous article'));
    expect(body, contains('href="/updates/first-news/"'));
    expect(body, contains('href="/updates/"'));

    final oldest = await renderPage(
      UpdatePage(complete, complete.updates!.items.last, draft: false),
    );
    expect(oldest, isNot(contains('Previous article')));

    final spanish = real.translations.single;
    final page = await renderPage(
      UpdatePage(spanish, spanish.updates!.items.last, draft: false),
    );
    expect(page, contains('26 de diciembre de 2026'));
  });
}

/// The address and the label of each link in [html].
List<(String, String)> _links(String html) => [
  for (final match in RegExp(
    '<a [^>]*href="([^"]*)"[^>]*>([^<]*)</a>',
  ).allMatches(html))
    (match[1]!, match[2]!.trim()),
];

/// The part of [page] from [start] to the next [end].
String _between(String page, String start, String end) {
  final from = page.indexOf(start);
  expect(from, isNonNegative, reason: start);
  return page.substring(from, page.indexOf(end, from));
}
