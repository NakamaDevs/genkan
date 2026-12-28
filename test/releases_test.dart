import 'package:nakamadevs_site/build.dart';
import 'package:test/test.dart';

/// NAK-1479: the check of the changelog entries against the CHANGELOG files
/// of the product.
void main() {
  const changelog =
      '# Changelog\n\n## [Unreleased]\n\n- Later.\n\n'
      '## [0.3.0] - 2026-03-03\n\n- Three.\n\n'
      '## [0.2.0] - 2026-02-02\n\n- Two.\n\n'
      '## [0.1.0] - 2026-01-01\n\n- One.\n';

  Release release(String version, DateTime date) => Release(
    platform: 'web',
    title: 'Web app',
    version: version,
    date: date,
    html: '',
  );

  test('ATODE-AC14: correct entries, with the newest one, have no problem', () {
    final result = compareReleases(
      [release('0.3.0', DateTime(2026, 3, 3))],
      {'web': changelog},
    );
    expect(result.wrong, isEmpty);
    expect(result.missing, isEmpty);
  });

  test('ATODE-AC14: a wrong date, an unknown version, and a newer release', () {
    final result = compareReleases(
      [
        release('0.2.0', DateTime(2026, 2, 3)),
        release('0.2.1', DateTime(2026, 2, 4)),
      ],
      {'web': changelog},
    );
    expect(result.wrong, [
      'web 0.2.0: the date is 2026-02-03, but the CHANGELOG has 2026-02-02.',
      'web 0.2.1: the CHANGELOG has no such version.',
    ]);
    expect(result.missing, ['web 0.3.0 (2026-03-03)']);
  });

  test('ATODE-AC14: a platform with no CHANGELOG file is wrong', () {
    final result = compareReleases([release('0.1.0', DateTime(2026))], {});
    expect(result.wrong, ['web 0.1.0: there is no CHANGELOG for `web`.']);
  });
}
