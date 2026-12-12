/// Reads the `content/` folder into a [SiteContent].
///
/// Each file is Markdown with metadata at the top, between two `---` lines.
/// The metadata is YAML. The folder decides what a file is:
///
/// | File | What it makes |
/// |---|---|
/// | `index.md` | The home page: titles, headline, and lead text. |
/// | `404.md` | The page for an address that does not exist. |
/// | `_services/`, `_work/`, `_team/` | A part of the home page. `index.md` is its title and menu label. Each other file is one card. |
/// | `_contact/index.md` | The contact part of the home page. |
/// | Each other `.md` file | A page of its own, at the path of the file. |
library;

import 'dart:io';

import 'package:markdown/markdown.dart' as md;
import 'package:yaml/yaml.dart';

import 'content.dart';

/// A content file is wrong. The message names the file and the problem.
class ContentException implements Exception {
  ContentException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// One content file: its name for messages, its metadata, and its text.
class _Doc {
  _Doc(this.source, this.meta, this.body);

  final String source;
  final Map<String, Object?> meta;
  final String body;

  String get html =>
      md.markdownToHtml(body, extensionSet: md.ExtensionSet.gitHubWeb).trim();

  Never fail(String problem) => throw ContentException('$source: $problem');

  /// Fails when the metadata has a key outside [allowed]. This finds a
  /// wrong spelling, which would otherwise do nothing.
  void allow(Set<String> allowed) {
    for (final key in meta.keys) {
      if (!allowed.contains(key)) {
        fail(
          'unknown metadata `$key`. Use: ${(allowed.toList()..sort()).join(', ')}.',
        );
      }
    }
  }

  String? text(String key) {
    final value = meta[key];
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty) fail('`$key` must be text.');
    return value.trim();
  }

  String need(String key) =>
      text(key) ?? fail('the metadata `$key` is missing.');

  int get order {
    final value = meta['order'];
    if (value == null) return 0;
    if (value is! int) fail('`order` must be a whole number.');
    return value;
  }

  bool get draft {
    final value = meta['draft'];
    if (value == null) return false;
    if (value is! bool) fail('`draft` must be true or false.');
    return value;
  }

  /// An address that a visitor can open: `https://`, or with [mail] also
  /// `mailto:`.
  String? address(String key, {bool mail = false}) {
    final value = text(key);
    if (value == null) return null;
    if (value.startsWith('https://') || (mail && value.startsWith('mailto:'))) {
      return value;
    }
    fail('`$key` must start with https://${mail ? ' or mailto:' : ''}.');
  }
}

_Doc _read(File file, String source) {
  final text = file.readAsStringSync().replaceAll('\r\n', '\n');
  final match = RegExp(
    r'^---\n(.*?)\n---(?:\n(.*))?$',
    dotAll: true,
  ).firstMatch(text);
  if (match == null) {
    throw ContentException(
      '$source: the file must start with metadata between two `---` lines.',
    );
  }
  final Object? yaml;
  try {
    yaml = loadYaml(match.group(1)!);
  } on YamlException catch (error) {
    throw ContentException(
      '$source: the metadata is not valid YAML: ${error.message}',
    );
  }
  if (yaml is! YamlMap) {
    throw ContentException('$source: the metadata must be `key: value` lines.');
  }
  return _Doc(source, {
    for (final entry in yaml.entries) '${entry.key}': entry.value,
  }, (match.group(2) ?? '').trim());
}

int _byOrder(_Doc a, _Doc b) {
  final order = a.order.compareTo(b.order);
  return order != 0 ? order : a.source.compareTo(b.source);
}

/// Reads [content]. [assets] is the `web/` folder: a `photo` must be a file
/// in it.
SiteContent loadContent(Directory content, {required Directory assets}) {
  final docs = <String, _Doc>{};
  if (!content.existsSync()) {
    throw ContentException(
      '${content.path}: the content folder does not exist.',
    );
  }
  for (final entity in content.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.md')) continue;
    final relative = entity.path
        .substring(content.path.length + 1)
        .replaceAll(r'\', '/');
    docs[relative] = _read(entity, 'content/$relative');
  }

  _Doc take(String relative) =>
      docs.remove(relative) ??
      (throw ContentException('content/$relative: the file is missing.'));

  List<_Doc> takeItems(String folder) {
    final names = docs.keys
        .where((name) => name.startsWith('$folder/'))
        .toList();
    return [for (final name in names) docs.remove(name)!]..sort(_byOrder);
  }

  final drafts = <String>[];
  void note(_Doc doc) {
    if (doc.draft) drafts.add(doc.source);
  }

  final homeDoc = take('index.md')
    ..allow({'title', 'description', 'headline', 'draft'});
  note(homeDoc);
  if (homeDoc.body.isEmpty) {
    homeDoc.fail('the lead text below the metadata is missing.');
  }
  final home = Home(
    title: homeDoc.need('title'),
    description: homeDoc.need('description'),
    headline: homeDoc.need('headline'),
    leadHtml: homeDoc.html,
  );

  Section<T> section<T>(
    String folder,
    Set<String> keys,
    T Function(_Doc doc) item,
  ) {
    final index = take('$folder/index.md')..allow({'title', 'nav', 'draft'});
    note(index);
    final items = takeItems(folder);
    for (final doc in items) {
      doc.allow({...keys, 'order', 'draft'});
      note(doc);
    }
    return Section(
      title: index.need('title'),
      nav: index.need('nav'),
      items: [for (final doc in items) item(doc)],
    );
  }

  final services = section('_services', {
    'title',
  }, (doc) => Service(title: doc.need('title'), html: doc.html));
  final work = section(
    '_work',
    {'title', 'kind', 'url'},
    (doc) => Product(
      title: doc.need('title'),
      kind: doc.need('kind'),
      url: doc.address('url') ?? doc.fail('the metadata `url` is missing.'),
      html: doc.html,
    ),
  );
  final team = section('_team', {'name', 'role', 'photo', 'links'}, (doc) {
    final photo = doc.text('photo');
    if (photo != null &&
        (photo.contains('..') || !File('${assets.path}/$photo').existsSync())) {
      doc.fail('the photo `$photo` is not a file in web/.');
    }
    final links = doc.meta['links'];
    if (links != null && links is! YamlMap) {
      doc.fail('`links` must be `Label: address` lines.');
    }
    return Person(
      source: doc.source,
      name: doc.need('name'),
      role: doc.text('role'),
      photo: photo,
      links: {
        if (links is YamlMap)
          for (final entry in links.entries)
            '${entry.key}': switch (entry.value) {
              final String value when value.startsWith('https://') => value,
              _ => doc.fail(
                'the link `${entry.key}` must start with https://.',
              ),
            },
      },
      bioHtml: doc.html,
    );
  });

  final contactDoc = take('_contact/index.md')
    ..allow({'title', 'nav', 'button', 'address', 'draft'});
  note(contactDoc);
  final contact = Contact(
    title: contactDoc.need('title'),
    nav: contactDoc.need('nav'),
    button: contactDoc.need('button'),
    address: contactDoc.address('address', mail: true),
    html: contactDoc.html,
  );

  final notFoundDoc = take('404.md')..allow({'title', 'draft'});
  note(notFoundDoc);
  final notFound = ContentPage(
    path: '404',
    title: notFoundDoc.need('title'),
    html: notFoundDoc.html,
  );

  // Every file that is left is a page of its own.
  final pages = <ContentPage>[];
  final sources = <String, String>{};
  for (final doc in docs.values.toList()..sort(_byOrder)) {
    final relative = doc.source.substring('content/'.length);
    if (relative.split('/').any((part) => part.startsWith('_'))) {
      doc.fail(
        'a folder that starts with `_` is a part of the home page. The site knows no part with this name.',
      );
    }
    final path = relative
        .replaceFirst(RegExp(r'(^|/)index\.md$'), '')
        .replaceFirst(RegExp(r'\.md$'), '');
    if (!RegExp(r'^[a-z0-9-]+(/[a-z0-9-]+)*$').hasMatch(path)) {
      doc.fail('a page path can hold only a to z, 0 to 9, and `-`.');
    }
    if (sources[path] case final other?) {
      doc.fail('this file and $other make the same page, /$path/.');
    }
    sources[path] = doc.source;
    doc.allow({'title', 'description', 'nav', 'order', 'draft'});
    note(doc);
    pages.add(
      ContentPage(
        path: path,
        title: doc.need('title'),
        description: doc.text('description'),
        nav: doc.text('nav'),
        order: doc.order,
        html: doc.html,
      ),
    );
  }

  return SiteContent(
    home: home,
    services: services,
    work: work,
    team: team,
    contact: contact,
    notFound: notFound,
    pages: pages,
    drafts: drafts..sort(),
  );
}
