import 'dart:io';

import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

/// NAK-1479: the pin and the download of the Atode demo.
void main() {
  late Directory temp;
  setUp(() => temp = Directory.systemTemp.createTempSync('genkan-demo-'));
  tearDown(() => temp.deleteSync(recursive: true));

  Matcher fails(String text) => throwsA(
    isA<BuildException>().having((e) => e.message, 'message', contains(text)),
  );

  group('ATODE-AC11: the pin', () {
    final sha = 'a' * 64;
    const address =
        'https://github.com/NakamaDevs/atode/releases/download/web-v1.0.0/demo.zip';

    DemoPin? read(String text) {
      final file = File('${temp.path}/pin.yaml')..writeAsStringSync(text);
      return DemoPin.read(
        file,
        repository: 'https://github.com/NakamaDevs/atode',
      );
    }

    test('the pin of today is a release, and its address has its version', () {
      final pin = DemoPin.read(
        File('pins/atode-demo.yaml'),
        repository: 'https://github.com/NakamaDevs/atode',
      )!;
      expect(
        pin.url,
        endsWith('/web-v${pin.version}/atode-web-demo-${pin.version}.zip'),
      );
    });

    test('three empty values mean no demo', () {
      expect(read('version:\nurl:\nsha256:\n'), isNull);
    });

    test('three values are a pin', () {
      final pin = read('version: 1.0.0\nurl: $address\nsha256: $sha\n')!;
      expect((pin.version, pin.url, pin.sha256), ('1.0.0', address, sha));
    });

    test('some of the values', () {
      expect(() => read('version: 1.0.0\nurl:\nsha256:\n'), fails('all three'));
    });

    test('an address outside the releases of the repository', () {
      expect(
        () => read(
          'version: 1.0.0\nurl: https://example.com/demo.zip\nsha256: $sha\n',
        ),
        fails('must start with'),
      );
    });

    test('a value that is not a SHA-256', () {
      expect(
        () => read('version: 1.0.0\nurl: $address\nsha256: abc\n'),
        fails('64'),
      );
    });
  });

  group('ATODE-AC12: the download', () {
    /// Makes a ZIP with [names] and gives its SHA-256.
    Future<String> zip(List<String> names) async {
      final result = await Process.run('python', [
        '-c',
        'import sys, zipfile, hashlib\n'
            'with zipfile.ZipFile(sys.argv[1], "w") as z:\n'
            '    for n in sys.argv[2:]: z.writestr(n, "x")\n'
            'print(hashlib.sha256(open(sys.argv[1], "rb").read()).hexdigest())',
        '${temp.path}/demo.zip',
        ...names,
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      return (result.stdout as String).trim();
    }

    Future<Directory> fetch(String sha) => fetchDemo(
      DemoPin(
        version: '1.0.0',
        url: Uri.file('${temp.path}/demo.zip').toString(),
        sha256: sha,
      ),
      work: Directory('${temp.path}/work'),
    );

    bool unpacked() =>
        Directory('${temp.path}/work').existsSync() &&
        Directory('${temp.path}/work')
            .listSync(recursive: true)
            .any((entity) => entity.path.endsWith('.html'));

    test('a correct ZIP is unpacked', () async {
      final folder = await fetch(await zip(['index.html', 'js/main.js']));
      expect(File('${folder.path}/index.html').existsSync(), isTrue);
      expect(File('${folder.path}/js/main.js').existsSync(), isTrue);
    });

    test('a ZIP that is already there needs no download', () async {
      final sha = await zip(['index.html']);
      await fetch(sha);
      File('${temp.path}/demo.zip').deleteSync();
      final folder = await fetch(sha);
      expect(File('${folder.path}/index.html').existsSync(), isTrue);
    });

    test('a wrong SHA-256', () async {
      await zip(['index.html']);
      await expectLater(fetch('b' * 64), fails('SHA-256'));
      expect(unpacked(), isFalse);
    });

    test('an unsafe path', () async {
      final sha = await zip(['index.html', '../out.html']);
      await expectLater(fetch(sha), fails('unsafe path'));
      expect(unpacked(), isFalse);
      expect(File('${temp.path}/out.html').existsSync(), isFalse);
    });

    test('no index.html', () async {
      final sha = await zip(['main.js']);
      await expectLater(fetch(sha), fails('no index.html'));
    });
  });

  test('ATODE-AC13: a demo file that names another host', () {
    void check(String name, String text) {
      final folder = Directory('${temp.path}/check')
        ..createSync(recursive: true);
      final file = File('${folder.path}/$name')..writeAsStringSync(text);
      try {
        checkDemo(folder);
      } finally {
        file.deleteSync();
      }
    }

    for (final (name, text) in [
      ('a.html', '<script defer src="https://cdn.example/x.js"></script>'),
      ('a.html', "<link rel=stylesheet href='//cdn.example/x.css'>"),
      ('a.html', '<base href="https://cdn.example/">'),
      ('a.css', '@import "https://cdn.example/x.css";'),
      ('a.css', 'a{background:url(//cdn.example/x.png)}'),
    ]) {
      expect(() => check(name, text), fails(name), reason: text);
    }
    // A link that a person can open is not a file that the page loads.
    expect(
      () => check('a.html', '<a href="https://example.com/">x</a>'),
      returnsNormally,
    );
    expect(
      () => check('a.html', '<script src="main.js"></script>'),
      returnsNormally,
    );
  });
}
