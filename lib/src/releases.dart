import 'content.dart';

String _day(DateTime date) => date.toIso8601String().substring(0, 10);

/// Compares the changelog entries of the site with the CHANGELOG files of
/// the product, by platform. `wrong` names each entry with a version or a
/// date that the file does not have. `missing` names each release that is
/// newer than the newest entry of its platform.
({List<String> wrong, List<String> missing}) compareReleases(
  List<Release> releases,
  Map<String, String> changelogs,
) {
  final wrong = <String>[];
  final versions = {
    for (final MapEntry(key: platform, value: text) in changelogs.entries)
      platform: {
        for (final match in RegExp(
          r'^## \[(\d[^\]]*)\] - (\d{4}-\d{2}-\d{2})',
          multiLine: true,
        ).allMatches(text))
          match[1]!: match[2]!,
      },
  };
  for (final release in releases) {
    final name = '${release.platform} ${release.version}';
    final known = versions[release.platform];
    if (known == null) {
      wrong.add('$name: there is no CHANGELOG for `${release.platform}`.');
      continue;
    }
    final date = known[release.version];
    if (date == null) {
      wrong.add('$name: the CHANGELOG has no such version.');
    } else if (date != _day(release.date)) {
      wrong.add(
        '$name: the date is ${_day(release.date)}, but the CHANGELOG has $date.',
      );
    }
  }
  final missing = [
    for (final MapEntry(key: platform, value: known) in versions.entries)
      // The CHANGELOG has its newest version first.
      for (final MapEntry(key: version, value: date) in known.entries.takeWhile(
        (entry) => !releases.any(
          (release) =>
              release.platform == platform && release.version == entry.key,
        ),
      ))
        '$platform $version ($date)',
  ];
  return (wrong: wrong, missing: missing);
}
