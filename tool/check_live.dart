// Checks that each address in the arguments serves the site:
//
// - the address answers 200 with the title of content/index.md;
// - an unknown address below it answers 404 with the title of
//   content/404.md.
//
// It follows no redirect, so a parking page or a login page fails the
// check. Exit 0 when every address passes, 1 when one fails, 2 for wrong
// arguments.
import 'dart:convert';
import 'dart:io';

import 'package:nakamadevs_site/build.dart';

Future<void> main(List<String> arguments) async {
  final addresses = [for (final argument in arguments) Uri.tryParse(argument)];
  if (addresses.isEmpty ||
      addresses.any(
        (uri) => uri == null || !uri.hasScheme || uri.host.isEmpty,
      )) {
    stderr.writeln('check_live.dart: give one or more complete addresses.');
    exit(2);
  }
  final content = loadContent(Directory('content'), assets: Directory('web'));
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  var failures = 0;

  Future<void> check(Uri uri, int status, String title) async {
    String problem;
    try {
      final request = await client.getUrl(uri)
        ..followRedirects = false;
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      final body = await utf8.decodeStream(response);
      if (response.statusCode != status) {
        problem = 'status ${response.statusCode}, expected $status';
      } else if (!body.contains('<title>$title</title>')) {
        problem = 'the page does not have the title "$title"';
      } else {
        stdout.writeln('ok   $uri ($status)');
        return;
      }
    } on Object catch (error) {
      problem = '$error';
    }
    failures++;
    stderr.writeln('FAIL $uri: $problem');
  }

  for (final uri in addresses.cast<Uri>()) {
    await check(uri, 200, content.home.title);
    await check(
      uri.resolve('no-such-page-check'),
      404,
      '${content.notFound.title} | NakamaDevs',
    );
  }
  client.close(force: true);
  exit(failures == 0 ? 0 : 1);
}
