import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

import 'support.dart';

/// NAK-1479: the Atode product site. The criteria are in
/// docs/specs/atode-site-v1.md.
void main() {
  const root = 'projects/atode';
  const repository = 'https://github.com/NakamaDevs/atode';
  const contributors = 'https://nakamadevs.github.io/atode/';

  late SiteContent real;
  late ProductSite atode;

  /// Each page of the product site, by its path, as a release page.
  late Map<String, String> pages;
  late Map<String, String> spanish;
  late Map<String, String> drafts;
  late Map<String, String> withDemo;
  late Map<String, String> spanishWithDemo;

  Future<Map<String, String>> render(
    SiteContent content, {
    bool draft = false,
    bool demo = false,
  }) async => {
    for (final MapEntry(key: path, value: page) in productPages(
      content,
      content.sites.single,
      draft: draft,
      demo: demo,
    ).entries)
      path: await renderPage(page),
  };

  setUpAll(() async {
    real = loadReal();
    atode = real.sites.single;
    pages = await render(real);
    spanish = await render(real.translations.single);
    drafts = await render(real, draft: true);
    withDemo = await render(real, demo: true);
    spanishWithDemo = await render(real.translations.single, demo: true);
  });

  test('ATODE-AC1: the site has each page, in each language', () {
    expect(
      pages.keys,
      containsAll([
        root,
        '$root/download',
        '$root/demo',
        '$root/docs',
        '$root/docs/start',
        '$root/docs/self-host',
        '$root/changelog',
        '$root/changelog/chrome-extension',
        '$root/privacy',
        '$root/terms',
      ]),
    );
    expect(spanish.keys, pages.keys);
    for (final MapEntry(key: path, value: page) in pages.entries) {
      expect(page, contains('<html lang="en">'), reason: path);
      expect('<h1'.allMatches(page), hasLength(1), reason: path);
      expect(real.paths, contains(path));
    }
    for (final MapEntry(key: path, value: page) in spanish.entries) {
      expect(page, contains('<html lang="es">'), reason: path);
      expect(
        page,
        contains('hreflang="en" href="https://nakamadevs.com/$path/"'),
        reason: path,
      );
    }
  });

  test('ATODE-AC1: the two languages have the same facts', () {
    final other = real.translations.single.sites.single;
    expect(other.features, hasLength(atode.features.length));
    expect(
      other.platforms.map(
        (platform) => (platform.status, platform.links.values.join(' ')),
      ),
      atode.platforms.map(
        (platform) => (platform.status, platform.links.values.join(' ')),
      ),
    );
    expect(
      other.guides.map((guide) => guide.slug),
      atode.guides.map((guide) => guide.slug),
    );
    expect(
      other.releases.map(
        (release) => (release.platform, release.version, release.date),
      ),
      atode.releases.map(
        (release) => (release.platform, release.version, release.date),
      ),
    );
  });

  test('ATODE-AC2: the home page shows the headline and the new UI', () {
    final home = pages[root]!;
    expect(home, contains('<title>${atode.home.title} | NakamaDevs</title>'));
    expect(_text(home), contains(atode.headline));
    expect(home, contains('href="/$root/download/"'));
    expect(home, contains('src="/projects/atode/links-light.webp"'));
    expect(home, contains('src="/projects/atode/links-dark.webp"'));
    expect(home, contains('alt="${atode.picture.alt}"'));
  });

  test('ATODE-AC2: the home page has the phone and one big statement', () {
    final home = pages[root]!;
    expect(home, contains('src="/${atode.phone.light}"'));
    expect(home, contains('src="/${atode.phone.dark}"'));
    expect(home, contains('id="statement"'));
    expect(_text(home), contains(atode.statement));
  });

  test('ATODE-AC7: the product menu has its links in order, and marks the '
      'page', () {
    String bar(String path) {
      final page = pages[path]!;
      final from = page.indexOf('data-test="product-menu"');
      return page.substring(from, page.indexOf('</nav>', from));
    }

    expect(
      RegExp('href="([^"]*)"').allMatches(bar(root)).map((match) => match[1]),
      [
        '/$root/',
        '/$root/download/',
        '/$root/demo/',
        '/$root/docs/',
        '/$root/changelog/',
        repository,
      ],
    );
    expect(bar(root), contains('src="/projects/icons/atode.svg"'));
    for (final path in [root, '$root/download', '$root/docs']) {
      expect('aria-current="page"'.allMatches(bar(path)), hasLength(1));
    }
    expect(bar('$root/docs/start'), contains('aria-current="true"'));
  });

  test('ATODE-AC3: each feature has a picture, code, or an open item', () {
    expect(atode.features, isNotEmpty);
    for (final feature in atode.features) {
      expect(pages[root], contains(feature.title));
      expect(
        feature.picture ?? feature.code ?? feature.wanted,
        isNotNull,
        reason: feature.title,
      );
    }
    expect(
      real.openItems.where((item) => item.contains('needs a picture:')),
      isNotEmpty,
    );
    expect(drafts[root], contains('data-test="picture-missing"'));
    expect(pages[root], isNot(contains('data-test="picture-missing"')));
  });

  test('ATODE-AC15: the features are panels of different widths, in full '
      'rows', () {
    final widths = [
      for (final match in RegExp(
        'data-columns="([236])"',
      ).allMatches(pages[root]!))
        int.parse(match[1]!),
    ];
    expect(widths, hasLength(atode.features.length));
    expect(widths.toSet(), {2, 3, 6});
    // No row has a hole.
    var row = 0;
    for (final width in widths) {
      row += width;
      expect(row, lessThanOrEqualTo(6));
      if (row == 6) row = 0;
    }
    expect(row, 0);
  });

  test('SITE-AC41: the headings are quiet', () {
    for (final MapEntry(key: path, value: page) in pages.entries) {
      for (final match in RegExp('<h[1-3][^>]*>').allMatches(page)) {
        expect(
          match[0],
          isNot(matches(RegExp('font-(bold|extrabold|black)|text-[789]xl'))),
          reason: path,
        );
      }
    }
  });

  test('ATODE-AC4: the download page shows each platform and its status', () {
    final page = pages['$root/download']!;
    for (final platform in atode.platforms) {
      expect(page, contains(platform.title));
      // A platform with no version yet has nothing to require.
      final exists = {
        PlatformStatus.available,
        PlatformStatus.beta,
      }.contains(platform.status);
      expect(platform.requirement, exists ? isNotNull : isNull);
      if (platform.requirement case final text?) expect(page, contains(text));
      for (final address in platform.links.values) {
        expect(page, contains('href="$address"'));
      }
    }
    PlatformStatus status(String slug) =>
        atode.platforms.singleWhere((platform) => platform.slug == slug).status;
    expect(status('chrome'), PlatformStatus.available);
    expect(status('macos'), PlatformStatus.beta);
    expect(status('ios'), PlatformStatus.soon);
    expect(status('windows'), PlatformStatus.planned);
    expect(page, contains('Coming soon'));
    expect(spanish['$root/download'], contains('Próximamente'));
  });

  test('ATODE-AC5: the guide shows its pages in groups', () {
    final list = pages['$root/docs']!;
    for (final guide in atode.guides) {
      expect(list, contains('href="/$root/docs/${guide.slug}/"'));
      expect(list, contains(guide.group));
      expect(list, contains(guide.description));
    }
    final page = pages['$root/docs/start']!;
    expect('aria-current="page"'.allMatches(page), hasLength(1));
    expect(
      page,
      matches(
        RegExp(
          '<a [^>]*href="/$root/docs/start/"[^>]*aria-current="page"'
          '|<a [^>]*aria-current="page"[^>]*href="/$root/docs/start/"',
        ),
      ),
    );
    expect(page, contains('href="/$root/docs/self-host/"'));
  });

  test('ATODE-AC5: each page of the guide has the groups at the side, and '
      'its own headings', () {
    for (final (site, base) in [(pages, ''), (spanish, '/es')]) {
      for (final path in ['', for (final g in atode.guides) '/${g.slug}']) {
        final page = site['$root/docs$path']!;
        final side = RegExp(
          '<nav[^>]*data-test="guide-menu".*?</nav>',
          dotAll: true,
        ).firstMatch(page)![0]!;
        for (final guide in atode.guides) {
          expect(side, contains('href="$base/$root/docs/${guide.slug}/"'));
        }
        expect('aria-current="page"'.allMatches(side), hasLength(1));
        final headings = [
          for (final match in RegExp('<h2 id="([^"]+)"').allMatches(page))
            match[1]!,
        ];
        expect(
          [
            for (final match in RegExp(
              'href="[^"#]*#([^"]+)"',
            ).allMatches(side))
              match[1]!,
          ],
          headings,
          reason: path,
        );
      }
    }
    expect(
      pages['$root/docs/your-data'],
      contains('href="/$root/docs/your-data/#make-a-backup"'),
    );
  });

  test('ATODE-AC16: the platforms are panels in full rows', () {
    for (final (site, content) in [
      (pages, real),
      (spanish, real.translations.single),
    ]) {
      final page = site['$root/download']!;
      final groups = <String, int>{};
      for (final platform in content.sites.single.platforms) {
        groups[platform.group] = (groups[platform.group] ?? 0) + 1;
      }
      final rows = RegExp(
        r'<section[^>]*data-test="platforms".*?</section>',
        dotAll: true,
      ).allMatches(page).map((match) => match[0]!).toList();
      expect(rows, hasLength(groups.length));
      for (final (index, MapEntry(key: group, value: count))
          in groups.entries.indexed) {
        expect(count, inInclusiveRange(2, 3), reason: group);
        expect(rows[index], contains(group));
        expect(rows[index], contains('data-columns="$count"'));
        final panels = RegExp(
          '<li.*?</li>',
          dotAll: true,
        ).allMatches(rows[index]).map((match) => match[0]!).toList();
        expect(panels, hasLength(count));
        for (final panel in panels) {
          expect(panel, contains('<svg'));
          expect(panel, contains('data-slot="badge"'));
        }
      }
    }
    String panel(String slug) => RegExp(
      '<li[^>]*id="$slug".*?</li>',
      dotAll: true,
    ).firstMatch(pages['$root/download']!)![0]!;
    for (final slug in ['ios', 'windows']) {
      expect(panel(slug), contains('No version yet'));
      expect(panel(slug), isNot(contains('https://')));
    }
    expect(panel('macos'), isNot(contains('No version yet')));
  });

  test('ATODE-AC17: the download page and the guide end with the links', () {
    for (final path in ['download', 'docs', 'docs/start']) {
      expect(pages['$root/$path'], isNot(contains(atode.closing)));
    }
    expect(pages[root], contains(atode.closing));
    expect(pages['$root/changelog'], contains(atode.closing));
  });

  test('ATODE-AC5: a code block keeps its lines as the file has them', () {
    final block = RegExp(r'<pre>\s*<code[^>]*>(mkdir[^<]*)</code>')
        .firstMatch(pages['$root/docs/self-host']!)![1]!;
    final lines = block.replaceAll('&#10;', '\n').trimRight().split('\n');
    expect(lines, hasLength(5));
    for (final line in lines) {
      expect(line, isNot(startsWith(' ')));
    }
  });

  test('ATODE-AC6: the changelog shows each release, the newest first', () {
    final all = pages['$root/changelog']!;
    final dates = [for (final release in atode.releases) release.date];
    expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
    for (final release in atode.releases) {
      final id = 'id="${release.platform}-${release.version}"';
      expect(all, contains(id));
      for (final platform in atode.releasePlatforms.keys) {
        expect(
          pages['$root/changelog/$platform'],
          platform == release.platform ? contains(id) : isNot(contains(id)),
        );
      }
    }
    expect(all, contains('December 23, 2026'));
    expect(spanish['$root/changelog'], contains('23 de diciembre de 2026'));
    for (final platform in atode.releasePlatforms.keys) {
      expect(all, contains('href="/$root/changelog/$platform/"'));
    }
  });

  test('ATODE-AC7: each page has the product menu and the links', () {
    for (final (site, base) in [(pages, ''), (spanish, '/es')]) {
      for (final MapEntry(key: path, value: page) in site.entries) {
        for (final address in [
          '$base/$root/',
          '$base/$root/download/',
          '$base/$root/docs/',
          '$base/$root/changelog/',
          '$base/$root/demo/',
          '$base/$root/privacy/',
          '$base/$root/terms/',
          repository,
          contributors,
        ]) {
          expect(page, contains('href="$address"'), reason: '$path: $address');
        }
      }
    }
  });

  test('ATODE-AC8: the privacy page and the terms are drafts', () {
    for (final folder in ['content', 'content/es']) {
      for (final name in ['privacy', 'terms']) {
        expect(
          real.openItems,
          contains('$folder/$root/$name.md has `draft: true`.'),
        );
      }
    }
    for (final site in [pages, spanish]) {
      expect(
        site['$root/privacy'],
        contains('href="https://atode.nakamadevs.com/privacy"'),
      );
    }
  });

  test('ATODE-AC9: with no demo, the page says that it comes soon', () {
    expect(pages['$root/demo'], contains('data-test="demo-soon"'));
    expect(pages['$root/demo'], contains('links-light.webp'));
    expect(spanish['$root/demo'], contains('data-test="demo-soon"'));
    expect(pages[root], isNot(contains('Try the demo')));
  });

  test('ATODE-AC10: with a demo, the pages link to it', () {
    // The demo itself has the address of the English page.
    expect(withDemo.keys, isNot(contains('$root/demo')));
    expect(withDemo[root], contains('Try the demo'));
    expect(withDemo[root], contains('href="/$root/demo/"'));
    // The demo is in English, so the Spanish page says so and opens it.
    final page = spanishWithDemo['$root/demo']!;
    expect(page, isNot(contains('data-test="demo-soon"')));
    expect(page, contains('en inglés'));
    expect(page, matches('<a [^>]*href="/$root/demo/"[^>]*>\\s*Abrir la demo'));
  });

  test('ATODE-AC19: the product page has the live frames', () {
    List<String> frames(String page) => [
      for (final match in RegExp(
        '<template>.*?(<iframe[^>]*>).*?</template>',
        dotAll: true,
      ).allMatches(page))
        match[1]!,
    ];
    String? value(String frame, String name) =>
        RegExp(' $name="([^"]*)"').firstMatch(frame)?[1];

    for (final site in [withDemo, spanishWithDemo]) {
      final found = frames(site[root]!);
      expect(
        [for (final frame in found) value(frame, 'src')],
        [
          '/$root/demo/',
          '/$root/demo/',
          '/$root/demo/?state=unread&amp;from=2026-12-01',
          '/$root/demo/#sessions',
          '/$root/demo/#settings',
        ],
      );
      for (final frame in found) {
        expect(value(frame, 'loading'), 'lazy');
        expect(
          value(frame, 'sandbox'),
          'allow-scripts allow-same-origin allow-forms',
        );
      }
      // A screen reader lists the frames by title, so each one differs.
      final titles = {for (final frame in found) value(frame, 'title')};
      expect(titles, hasLength(found.length));
      expect(titles, everyElement(isNotEmpty));
      expect(site[root], contains('src="/${atode.picture.light}"'));
      expect(site[root], contains('src="/${atode.phone.light}"'));
      // The page has `<base href="/">`, so a link in it needs the full path.
      final base = site == withDemo ? '' : '/es';
      final skips = RegExp('<template>\\s*<a [^>]*href="$base/$root/#([^"]+)"')
          .allMatches(site[root]!)
          .map((match) => match[1]!)
          .toSet();
      expect(skips, hasLength(found.length));
      for (final id in skips) {
        expect('id="$id"'.allMatches(site[root]!), hasLength(1));
      }
      for (final MapEntry(key: path, value: page) in site.entries) {
        if (path != root) expect(page, isNot(contains('<iframe')));
      }
    }
    for (final page in [...pages.values, ...spanish.values]) {
      expect(page, isNot(contains('<iframe')));
    }
  });

  test('SITE-AC10: each page loads one own script and nothing else', () {
    for (final site in [pages, spanish, drafts, withDemo, spanishWithDemo]) {
      for (final MapEntry(key: path, value: page) in site.entries) {
        expect(loadProblems(page), isEmpty, reason: path);
      }
    }
  });

  group('the build', () {
    late Directory temp;
    setUp(() => temp = Directory.systemTemp.createTempSync('genkan-product-'));
    tearDown(() => temp.deleteSync(recursive: true));

    Future<void> build(Map<String, Directory> demos) => buildSite(
      root: Directory.current,
      assets: Directory('web'),
      out: Directory('${temp.path}/site'),
      content: real,
      release: true,
      demos: demos,
    );

    Directory demo(String html) {
      final folder = Directory('${temp.path}/demo')..createSync();
      File('${folder.path}/index.html').writeAsStringSync(html);
      File('${folder.path}/main.js').writeAsStringSync('1;');
      return folder;
    }

    bool written(String path) => File('${temp.path}/site/$path').existsSync();

    test('ATODE-AC1, ATODE-AC9: writes each page, and no demo', () async {
      await build(const {});
      for (final path in pages.keys) {
        expect(written('$path/index.html'), isTrue, reason: path);
        expect(written('es/$path/index.html'), isTrue, reason: path);
      }
      expect(written('$root/demo/main.js'), isFalse);
    });

    test(
      'ATODE-AC10: the demo is the only page with its own scripts',
      () async {
        const html = '<script src="main.js"></script>';
        await build({'atode': demo(html)});
        expect(
          File('${temp.path}/site/$root/demo/index.html').readAsStringSync(),
          html,
        );
        expect(written('$root/demo/main.js'), isTrue);
        expect(written('es/$root/demo/index.html'), isTrue);
        expect(written('es/$root/demo/main.js'), isFalse);
        for (final entity in Directory(
          '${temp.path}/site',
        ).listSync(recursive: true)) {
          if (entity is! File || !entity.path.endsWith('.html')) continue;
          if (entity.path.endsWith('/site/$root/demo/index.html')) continue;
          expect(
            loadProblems(entity.readAsStringSync()),
            isEmpty,
            reason: entity.path,
          );
        }
      },
    );

    test('ATODE-AC13: a demo that names another host stops it', () async {
      await expectLater(
        build({
          'atode': demo('<script src="https://cdn.example/x.js"></script>'),
        }),
        throwsA(isA<BuildException>()),
      );
    });
  });

  group('a wrong file:', () {
    late Directory site;
    setUp(() => site = copyReal());
    tearDown(() => site.deleteSync(recursive: true));

    void write(String name, String text) =>
        File('${site.path}/content/$root/$name')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(text);

    void expectError(String message) => expect(
      () => loadIn(site),
      throwsA(
        isA<ContentException>().having((e) => e.message, 'message', message),
      ),
    );

    test('ATODE-AC4: an unknown status', () {
      write(
        '_platforms/chrome.md',
        '---\ntitle: Chrome\nstatus: great\ngroup: Browser\nicon: puzzle\nrequirement: Chrome\n---\n',
      );
      expectError(
        'content/$root/_platforms/chrome.md: `status` must be available, beta, soon, or planned.',
      );
    });

    test('ATODE-AC4: a platform that exists, with no requirement', () {
      write(
        '_platforms/chrome.md',
        '---\ntitle: Chrome\nstatus: beta\ngroup: Browser\nicon: puzzle\n---\n',
      );
      expectError(
        'content/$root/_platforms/chrome.md: the metadata `requirement` is missing.',
      );
    });

    test('ATODE-AC16: a platform with no group, or an unknown icon', () {
      write(
        '_platforms/chrome.md',
        '---\ntitle: Chrome\nstatus: soon\nicon: puzzle\n---\n',
      );
      expectError(
        'content/$root/_platforms/chrome.md: the metadata `group` is missing.',
      );
      write(
        '_platforms/chrome.md',
        '---\ntitle: Chrome\nstatus: soon\ngroup: Browser\nicon: logo\n---\n',
      );
      expectError(
        'content/$root/_platforms/chrome.md: `icon` must be one of: puzzle, browser, laptop, desktop, phone, terminal, keyboard, server.',
      );
    });

    test('ATODE-AC20: a demo view that is not a part of an address, or that '
        'has no picture', () {
      write(
        '_features/data.md',
        '---\ntitle: Data\ncode: x\ndemo: "https://other.example/"\n---\n',
      );
      expectError(
        'content/$root/_features/data.md: `demo` must start with ? or #, such as "#sessions".',
      );
      write(
        '_features/data.md',
        '---\ntitle: Data\ncode: x\ndemo: "#settings"\n---\n',
      );
      expectError(
        'content/$root/_features/data.md: `demo` needs an `image`, for a reader who cannot see the demo.',
      );
    });

    test('ATODE-AC6: a release with a wrong file name', () {
      write('changelog/web.md', '---\ntitle: Web app\n---\nText.\n');
      expectError(
        'content/$root/changelog/web.md: the name of a release must be `<date>-<platform>-<version>.md`, such as 2026-01-31-web-1.2.3.md.',
      );
    });

    test('a file that the product site does not know', () {
      write('extra.md', '---\ntitle: Extra\n---\n');
      expectError(
        'content/$root/extra.md: the site of a product knows no file with this name.',
      );
    });

    test('a missing page', () {
      File('${site.path}/content/$root/download.md').deleteSync();
      expectError('content/$root/download.md: the file is missing.');
    });
  });
}

/// The words of [html] with no tags: a heading can have two tones.
String _text(String html) =>
    html.replaceAll(RegExp('<[^>]*>'), '').replaceAll(RegExp(r'\s+'), ' ');
