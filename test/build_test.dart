import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

import 'support.dart';

void main() {
  late Directory temp;

  setUp(() => temp = Directory.systemTemp.createTempSync('genkan-site-'));
  tearDown(() => temp.deleteSync(recursive: true));

  Directory out() => Directory('${temp.path}/site');

  Future<void> build(
    SiteContent content, {
    required bool release,
    Directory? assets,
    String? tailwind,
  }) => buildSite(
    root: Directory.current,
    assets: assets ?? Directory('web'),
    out: out(),
    content: content,
    release: release,
    tailwind: tailwind ?? 'tailwindcss',
  );

  String read(String name) => File('${out().path}/$name').readAsStringSync();

  test(
    'SITE-AC12: a draft build writes the pages, the icon, and the stylesheet',
    () async {
      await build(loadReal(), release: false);
      for (final name in [
        'index.html',
        '404.html',
        'favicon.svg',
        'styles.css',
      ]) {
        expect(
          File('${out().path}/$name').lengthSync(),
          greaterThan(0),
          reason: name,
        );
      }
      expect(read('index.html'), contains('data-test="draft"'));
      expect(read('404.html'), contains('data-test="draft"'));
    },
  );

  test('SITE-AC13: the stylesheet holds the theme and the classes of the components', () async {
    await build(loadReal(), release: false);
    final css = read('styles.css');
    // From styles/site.tw.css, from lib/src/site.dart, and from shadcn_jaspr.
    expect(css, contains('--primary:'));
    expect(css, contains('.bg-brand-coral'));
    expect(css, contains('.bg-card'));
    expect(css, contains('.prose'));
    expect(css, contains('prefers-color-scheme:dark'));
    expect(css, isNot(contains('@import')));
    expect(css, isNot(contains('url(')));
    expect(css.length, lessThan(60 * 1024));
  });

  test(
    'SITE-AC7: a release build with open items writes nothing and names them',
    () async {
      await expectLater(
        build(loadReal(), release: true),
        throwsA(
          isA<OpenItemsException>().having(
            (error) => error.toString(),
            'message',
            allOf(
              contains('not ready for release'),
              contains('- content/_team/kei.md has no `photo`.'),
            ),
          ),
        ),
      );
      expect(out().existsSync(), isFalse);
    },
  );

  test('SITE-AC18: a release build of complete content writes each page at its path', () async {
    await build(
      loadFixture(),
      release: true,
      assets: Directory('${fixture.path}/web'),
    );
    for (final name in [
      'index.html',
      'about/index.html',
      'legal/privacy/index.html',
      'team/ada.svg',
    ]) {
      expect(File('${out().path}/$name').existsSync(), isTrue, reason: name);
    }
    for (final name in ['index.html', 'about/index.html', '404.html']) {
      expect(read(name), isNot(contains('data-test="draft"')), reason: name);
    }
    expect(read('index.html'), isNot(contains('noindex')));
    expect(
      read('legal/privacy/index.html'),
      contains('<p>We collect nothing.</p>'),
    );
  });

  test(
    'SITE-AC18: a file in web/ with the address of a page stops the build',
    () async {
      final assets = Directory('${temp.path}/web')..createSync();
      File('${assets.path}/about/index.html')
        ..parent.createSync()
        ..writeAsStringSync('x');
      await expectLater(
        build(loadFixture(), release: false, assets: assets),
        throwsA(
          isA<BuildException>().having(
            (error) => error.message,
            'message',
            'web/about/index.html has the same address as a page. Remove the file.',
          ),
        ),
      );
    },
  );

  test('SITE-AC14: a missing Tailwind CLI gives a plain error', () async {
    await expectLater(
      build(loadReal(), release: false, tailwind: 'no-such-tailwind-cli'),
      throwsA(
        isA<BuildException>().having(
          (error) => error.message,
          'message',
          contains('Cannot start the Tailwind CLI "no-such-tailwind-cli"'),
        ),
      ),
    );
  });

  test(
    'SITE-AC15: the build command refuses a release with open items',
    () async {
      final result = await Process.run(Platform.resolvedExecutable, [
        'run',
        'tool/build.dart',
        '--release',
      ]);
      expect(result.exitCode, 1);
      expect(
        result.stderr,
        contains('content/_contact/index.md has no `address`.'),
      );
    },
  );

  test('SITE-AC15: the build command refuses an unknown argument', () async {
    final result = await Process.run(Platform.resolvedExecutable, [
      'run',
      'tool/build.dart',
      '--fast',
    ]);
    expect(result.exitCode, 2);
    expect(result.stderr, contains('unknown argument "--fast"'));
  });
}
