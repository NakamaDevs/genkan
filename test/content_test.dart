import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  group('the content of today', () {
    late SiteContent content;
    setUpAll(() => content = loadReal());

    test('SITE-AC7: the open items name each draft and each missing part', () {
      expect(content.openItems, [
        'content/_contact/index.md is a draft. Approve the text, then remove `draft: true`.',
        'content/_services/agent-driven-delivery.md is a draft. Approve the text, then remove `draft: true`.',
        'content/_services/apps.md is a draft. Approve the text, then remove `draft: true`.',
        'content/_services/backends.md is a draft. Approve the text, then remove `draft: true`.',
        'content/_services/infrastructure.md is a draft. Approve the text, then remove `draft: true`.',
        'content/index.md is a draft. Approve the text, then remove `draft: true`.',
        'content/_contact/index.md has no `address`.',
        'content/_team/kei.md has no `role`.',
        'content/_team/kei.md has no `photo`.',
        'content/_team/kei.md has no bio text below the metadata.',
        'content/_team/hector.md has no `role`.',
        'content/_team/hector.md has no `photo`.',
        'content/_team/hector.md has no bio text below the metadata.',
      ]);
    });

    test('SITE-AC4: every product links to a public NakamaDevs repository', () {
      expect(content.work.items, hasLength(6));
      for (final product in content.work.items) {
        expect(
          product.url,
          startsWith('https://github.com/NakamaDevs/'),
          reason: product.title,
        );
        expect(product.html, isNotEmpty, reason: product.title);
      }
    });

    test('SITE-AC5: the team is Kei and Hector, in that order', () {
      expect(content.team.items.map((person) => person.name), [
        'Kei',
        'Hector De Diego',
      ]);
      expect(content.team.items.map((person) => person.initials), ['K', 'HD']);
    });
  });

  group('SITE-AC16: the loader reads the folder structure', () {
    late SiteContent content;
    setUpAll(() => content = loadFixture());

    test('complete content has no open item', () {
      expect(content.openItems, isEmpty);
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
          'legal/privacy',
          'about',
        ]);
        expect(content.pages.last.nav, 'About');
        expect(content.pages.first.nav, isNull);
        expect(
          content.pages.last.html,
          contains('<h2 id="a-heading">A heading</h2>'),
        );
      },
    );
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
        'content/legal/privacy/index.md is a draft. Approve the text, then remove `draft: true`.',
      ]);
    });
  });
}
