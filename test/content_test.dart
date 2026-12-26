import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  group('the content of today', () {
    late SiteContent content;
    setUpAll(() => content = loadReal());

    test('SITE-AC7: the open items name each missing part', () {
      expect(content.openItems, [
        // The owners approve the privacy text (NAK-1456).
        'content/privacy.md has `draft: true`.',
        // The owners approve these texts (NAK-1478).
        'content/projects/atode/privacy.md has `draft: true`.',
        'content/projects/atode/terms.md has `draft: true`.',
        'content/terms.md has `draft: true`.',
        'content/updates/2026-12-26-a-new-front-door.md has `draft: true`.',
        'content/vision.md has `draft: true`.',
        'content/projects/atode/index.md needs a picture: the new UI at the width of a phone',
        'content/projects/atode/_features/save.md needs a picture: the popup of the Chrome extension with the new UI',
        'content/projects/atode/_features/sessions.md needs a picture: the Sessions view of the web app with the new UI',
        'content/_team/kei.md has no `role`.',
        'content/_team/kei.md has no bio text below the metadata.',
        'content/_team/hector.md has no `role`.',
        'content/_team/hector.md has no bio text below the metadata.',
        'content/es/privacy.md has `draft: true`.',
        'content/es/projects/atode/privacy.md has `draft: true`.',
        'content/es/projects/atode/terms.md has `draft: true`.',
        'content/es/terms.md has `draft: true`.',
        'content/es/updates/2026-12-26-a-new-front-door.md has `draft: true`.',
        'content/es/vision.md has `draft: true`.',
        'content/es/projects/atode/index.md needs a picture: la nueva interfaz con el ancho de un teléfono',
        'content/es/projects/atode/_features/save.md needs a picture: el menú de la extensión de Chrome con la nueva interfaz',
        'content/es/projects/atode/_features/sessions.md needs a picture: la vista de sesiones de la app web con la nueva interfaz',
        'content/es/_team/kei.md has no `role`.',
        'content/es/_team/kei.md has no bio text below the metadata.',
        'content/es/_team/hector.md has no `role`.',
        'content/es/_team/hector.md has no bio text below the metadata.',
      ]);
    });

    test('SITE-AC4: every product links to a public NakamaDevs repository', () {
      expect(content.work.items, hasLength(4));
      for (final product in content.work.items) {
        expect(
          product.url,
          startsWith('https://github.com/NakamaDevs/'),
          reason: product.title,
        );
        expect(product.html, isNotEmpty, reason: product.title);
      }
    });

    test('SITE-AC27: Atode has its own page', () {
      expect(content.addressOf(content.work.items.first), '/projects/atode/');
      final spanish = content.translations.single;
      expect(
        spanish.addressOf(spanish.work.items.first),
        '/es/projects/atode/',
      );
    });

    test('SITE-AC34: each page exists in each language', () {
      expect(content.locales.keys, ['en', 'es']);
      expect(content.locales['es'], content.locales['en']);
      expect(
        content.locales['en'],
        containsAll(['vision', 'updates', 'privacy', 'terms']),
      );
    });

    test('SITE-AC5: the team is Kei and Hector, in that order', () {
      expect(content.team.items.map((person) => person.name), ['Kei', 'Lecks']);
      expect(content.team.items.map((person) => person.initials), ['K', 'L']);
    });
  });

  group('SITE-AC16: the loader reads the folder structure', () {
    late SiteContent content;
    setUpAll(() => content = loadFixture());

    test('complete content has no open item', () {
      expect(content.openItems, isEmpty);
    });

    test(
      'SITE-AC21: index.md gives the footer links, in the order of the file',
      () {
        expect(content.home.links, {
          'Code': 'https://code.site.example/studio',
          'Chat': 'https://chat.site.example/join',
        });
        expect(content.home.links.keys, ['Code', 'Chat']);
      },
    );

    test('SITE-AC22: _community/index.md is the community part', () {
      final community = content.community!;
      expect(community.title, 'Talk with us');
      expect(community.button, 'Join the chat');
      expect(community.address, 'https://chat.site.example/join');
      expect(community.image, 'community.svg');
      expect(community.html, '<p>We answer in the open.</p>');
    });

    test('index.md is the home page, and its text is the lead', () {
      expect(content.home.title, 'Example Studio');
      expect(content.home.headline, 'A headline');
      expect(
        content.home.leadHtml,
        '<p>A lead with <strong>bold</strong> text.</p>',
      );
    });

    test('a `_` folder is a part: index.md is its title, each other file is a card', () {
      expect(content.services.title, 'Services title');
      expect(content.services.nav, 'Services');
      expect(content.services.items.map((service) => service.title), [
        'First service',
        'Second service',
      ]);
      expect(content.team.items.single.links, {
        'GitHub': 'https://github.com/ada-example',
      });
      expect(content.team.items.single.bioHtml, contains('<em>small</em>'));
      expect(content.contact.address, 'mailto:hello@site.example');
    });

    test(
      'SITE-AC18: each other file is a page at its path, sorted by `order`',
      () {
        expect(content.pages.map((page) => page.path), [
          'projects/thing',
          'legal/privacy',
          'about',
        ]);
        expect(content.pages.last.nav, 'About');
        expect(content.pages.first.nav, isNull);
        expect(content.vision.title, 'Our plan');
        expect(
          content.pages.last.html,
          contains('<h2 id="a-heading">A heading</h2>'),
        );
      },
    );
  });

  test('SITE-AC30: the articles come from updates/, the newest first', () {
    final updates = loadFixture().updates!;
    expect(updates.page.title, 'News title');
    expect(updates.items.map((update) => update.slug), [
      'second-news',
      'first-news',
    ]);
    expect(updates.items.last.author, 'Ada Example');
    expect(updates.items.last.date, DateTime(2026, 1, 5));
  });

  group('SITE-AC17: a wrong file gives an error that names it', () {
    late Directory site;
    setUp(() => site = copyFixture());
    tearDown(() => site.deleteSync(recursive: true));

    void write(String name, String text) {
      File('${site.path}/content/$name')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(text);
    }

    void expectError(String message) {
      expect(
        () => loadIn(site),
        throwsA(
          isA<ContentException>().having(
            (error) => error.message,
            'message',
            message,
          ),
        ),
      );
    }

    test('no metadata', () {
      write('about.md', 'Only text.\n');
      expectError(
        'content/about.md: the file must start with metadata between two `---` lines.',
      );
    });

    test('metadata that is not YAML', () {
      write('about.md', '---\ntitle: [\n---\n');
      expect(
        () => loadIn(site),
        throwsA(
          isA<ContentException>().having(
            (error) => error.message,
            'message',
            startsWith('content/about.md: the metadata is not valid YAML:'),
          ),
        ),
      );
    });

    test('an unknown key', () {
      write('about.md', '---\ntitel: About\n---\n');
      expectError(
        'content/about.md: unknown metadata `titel`. Use: description, draft, nav, order, title.',
      );
    });

    test('a missing key', () {
      write('_work/thing.md', '---\ntitle: Thing\nkind: App\n---\n');
      expectError('content/_work/thing.md: the metadata `url` is missing.');
    });

    test('an address that is not https', () {
      write(
        '_work/thing.md',
        '---\ntitle: Thing\nkind: App\nurl: javascript:alert(1)\n---\n',
      );
      expectError('content/_work/thing.md: `url` must start with https://.');
    });

    test('a photo that is not in web/', () {
      write(
        '_team/ada.md',
        '---\nname: Ada Example\nphoto: team/none.jpg\n---\n',
      );
      expectError(
        'content/_team/ada.md: the photo `team/none.jpg` is not a file in web/.',
      );
    });

    test('a footer link that is not https', () {
      write(
        'index.md',
        '---\ntitle: T\ndescription: D\nheadline: H\nlinks:\n  Chat: http://chat.site.example\n---\nLead.\n',
      );
      expectError(
        'content/index.md: the link `Chat` must start with https://, or be the path of a page, such as /privacy/.',
      );
    });

    test('SITE-AC21: a footer link to a page that does not exist', () {
      write(
        'index.md',
        '---\ntitle: T\ndescription: D\nheadline: H\nlinks:\n  Rules: /rules/\n---\nLead.\n',
      );
      expectError(
        'content/index.md: the link `Rules` goes to /rules/, which is not a page of this language.',
      );
    });

    test('SITE-AC27: a page of a product that does not exist', () {
      write('projects/none/index.md', '---\ntitle: None\n---\n');
      expectError(
        'content/projects/none/index.md: the product `none` has no file in _work/.',
      );
    });

    test('SITE-AC28: an announcement of a product that does not exist', () {
      write(
        '_announcement/index.md',
        '---\nlabel: L\ntitle: T\nproduct: none\nbutton: B\n---\n',
      );
      expectError(
        'content/_announcement/index.md: the product `none` has no file in _work/.',
      );
    });

    test('a site with no vision page', () {
      File('${site.path}/content/vision.md').deleteSync();
      expectError('content/vision.md: the file is missing.');
    });

    group('SITE-AC32: a wrong article:', () {
      String text({
        String date = '2026-04-01',
        String author = 'author: A\n',
      }) => '---\ntitle: T\n${author}date: $date\n---\nText.\n';

      test('a file name with no date', () {
        write('updates/news.md', text());
        expectError(
          'content/updates/news.md: the name of an article must be `<date>-<slug>.md`, such as 2026-01-31-a-title.md.',
        );
      });

      test('a date that does not exist', () {
        write('updates/2026-02-31-news.md', text(date: '2026-02-31'));
        expectError(
          'content/updates/2026-02-31-news.md: the date 2026-02-31 does not exist.',
        );
      });

      test('a date that differs from the file name', () {
        write('updates/2026-04-02-news.md', text());
        expectError(
          'content/updates/2026-04-02-news.md: `date` must be 2026-04-02, the date in the file name.',
        );
      });

      test('no author', () {
        write('updates/2026-04-01-news.md', text(author: ''));
        expectError(
          'content/updates/2026-04-01-news.md: the metadata `author` is missing.',
        );
      });

      test('two articles with one slug', () {
        write('updates/2026-04-01-first-news.md', text());
        expectError(
          'content/updates/2026-04-01-first-news.md: this file and content/updates/2026-01-05-first-news.md make the same page, /updates/first-news/.',
        );
      });
    });

    test('a community image that is not in web/', () {
      write(
        '_community/index.md',
        '---\ntitle: Talk\nbutton: Join\nimage: none.jpg\n---\n',
      );
      expectError(
        'content/_community/index.md: the image `none.jpg` is not a file in web/.',
      );
    });

    test('SITE-AC22: a community part with no address is an open item', () {
      write(
        '_community/index.md',
        '---\ntitle: Talk\nbutton: Join\nimage: community.svg\n---\n',
      );
      expect(loadIn(site).openItems, [
        'content/_community/index.md has no `address`.',
      ]);
    });

    test('SITE-AC22: a site with no community file has no community part', () {
      File('${site.path}/content/_community/index.md').deleteSync();
      expect(loadIn(site).community, isNull);
    });

    test('a missing file of the structure', () {
      File('${site.path}/content/_contact/index.md').deleteSync();
      expectError('content/_contact/index.md: the file is missing.');
    });

    test('two files for one page', () {
      write('about/index.md', '---\ntitle: About again\n---\n');
      expectError(
        'content/about.md: this file and content/about/index.md make the same page, /about/.',
      );
    });

    test('a `_` folder that the site does not know', () {
      write('_news/one.md', '---\ntitle: One\n---\n');
      expectError(
        'content/_news/one.md: a folder that starts with `_` is a part of the home page. '
        'The site knows no part with this name.',
      );
    });

    test('a page path with other characters', () {
      write('About Us.md', '---\ntitle: About\n---\n');
      expectError(
        'content/About Us.md: a page path can hold only a to z, 0 to 9, and `-`.',
      );
    });

    test('a draft file is an open item', () {
      write(
        'legal/privacy/index.md',
        '---\ntitle: Privacy\ndraft: true\n---\nText.\n',
      );
      expect(loadIn(site).openItems, [
        'content/legal/privacy/index.md has `draft: true`.',
      ]);
    });
  });
}
