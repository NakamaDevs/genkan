/// Reads the `content/` folder into a [SiteContent].
///
/// Each file is Markdown with metadata at the top, between two `---` lines.
/// The metadata is YAML. The folder decides what a file is:
///
/// | File | What it makes |
/// |---|---|
/// | `index.md` | The home page: titles, headline, and lead text. |
/// | `404.md` | The page for an address that does not exist. |
/// | `vision.md` | The page with the plan, the team, and the community part. |
/// | `_services/`, `_projects/` | A part of the home page. `index.md` is its title and menu label. Each other file is one card. |
/// | `_team/` | The team, on the vision page. The files are as above. |
/// | `_contact/index.md` | The contact part of the home page. |
/// | `_announcement/index.md` | The product announcement of the home page. The file is optional. |
/// | `_community/index.md` | The community part of the vision page. The file is optional. |
/// | `updates/index.md` | The list of the articles. The folder is optional. |
/// | `updates/<date>-<slug>.md` | One article, at `/updates/<slug>/`. |
/// | `projects/<slug>.md` | The page of the product `_projects/<slug>.md`. |
/// | `projects/<slug>/` | The site of the product `_projects/<slug>.md`, when the folder has an `index.md`. |
/// | Each other `.md` file | A page of its own, at the path of the file. |
///
/// `content/es/` holds the same structure in Spanish. Its pages are below
/// `/es/`. The folder is optional.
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

  String get html {
    final html = md
        .markdownToHtml(body, extensionSet: md.ExtensionSet.gitHubWeb)
        .trim();
    // Jaspr indents each new line of the page. In a code block a reader
    // sees that, so the block has no new line in the file.
    return html.replaceAllMapped(
      RegExp('<pre>.*?</pre>', dotAll: true),
      (match) => match[0]!
          .replaceFirst('\n</code>', '</code>')
          .replaceAll('\n', '&#10;'),
    );
  }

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

  /// The `links` metadata: `Label: address` lines, in the order of the
  /// file. Each address must start with `https://`, or with [own] be the
  /// path of a page of the site.
  Map<String, String> links({bool own = false}) {
    final value = meta['links'];
    if (value == null) return const {};
    if (value is! YamlMap) fail('`links` must be `Label: address` lines.');
    return {
      for (final entry in value.entries)
        '${entry.key}': switch (entry.value) {
          final String address
              when address.startsWith('https://') ||
                  (own && _ownPath.hasMatch(address)) =>
            address,
          _ => fail(
            'the link `${entry.key}` must start with https://'
            '${own ? ', or be the path of a page, such as /privacy/' : ''}.',
          ),
        },
    };
  }

  void also(void Function(_Doc doc) action) => action(this);

  /// The file in [assets] that the metadata [key] names, or null.
  String? asset(String key, Directory assets) {
    final value = text(key);
    if (value != null &&
        (value.contains('..') || !File('${assets.path}/$value').existsSync())) {
      fail('the $key `$value` is not a file in web/.');
    }
    return value;
  }
}

final _ownPath = RegExp(r'^/([a-z0-9-]+/)+$');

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

/// The file name of [doc] without `.md`.
String _slug(_Doc doc) => doc.source.split('/').last.replaceFirst('.md', '');

/// The date [day], such as `2026-01-31`, from the file name of [doc].
DateTime _date(_Doc doc, String day) {
  final date = DateTime.parse(day);
  // `DateTime` makes March 3 from February 31.
  if (!date.toIso8601String().startsWith(day)) {
    doc.fail('the date $day does not exist.');
  }
  return date;
}

/// The release in [doc]. The file name gives its date, its platform, and
/// its version.
Release _release(_Doc doc) {
  doc.allow({'title', 'draft'});
  final name = RegExp(
    r'/changelog/(\d{4}-\d{2}-\d{2})-([a-z]+(?:-[a-z]+)*)-(\d+\.\d+\.\d+)\.md$',
  ).firstMatch(doc.source);
  if (name == null) {
    doc.fail(
      'the name of a release must be `<date>-<platform>-<version>.md`, such as 2026-01-31-web-1.2.3.md.',
    );
  }
  return Release(
    platform: name.group(2)!,
    title: doc.need('title'),
    version: name.group(3)!,
    date: _date(doc, name.group(1)!),
    html: doc.html,
  );
}

/// The article in [doc]. The file name gives its date and its address.
Update _update(_Doc doc, Picture? cover) {
  final name = RegExp(r'/updates/(\d{4}-\d{2}-\d{2})-([a-z0-9-]+)\.md$')
      .firstMatch(doc.source);
  if (name == null) {
    doc.fail(
      'the name of an article must be `<date>-<slug>.md`, such as 2026-01-31-a-title.md.',
    );
  }
  final day = name.group(1)!;
  final date = _date(doc, day);
  if (doc.need('date') != day) {
    doc.fail('`date` must be $day, the date in the file name.');
  }
  return Update(
    slug: name.group(2)!,
    title: doc.need('title'),
    author: doc.need('author'),
    date: date,
    cover: cover ?? doc.fail('the metadata `cover` is missing.'),
    description: doc.text('description'),
    html: doc.html,
  );
}

int _byOrder(_Doc a, _Doc b) {
  final order = a.order.compareTo(b.order);
  return order != 0 ? order : a.source.compareTo(b.source);
}

/// Reads [content]. [assets] is the `web/` folder: a `photo` must be a file
/// in it. Each folder of [translationLocales] in [content] is the same site
/// in that language.
SiteContent loadContent(Directory content, {required Directory assets}) {
  final main = _load(content, assets: assets, locale: defaultLocale);
  final translations = [
    for (final locale in translationLocales)
      if (Directory('${content.path}/$locale') case final folder
          when folder.existsSync())
        _load(folder, assets: assets, locale: locale),
  ];
  final locales = {
    for (final site in [main, ...translations]) site.locale: site.paths,
  };
  SiteContent complete(SiteContent site, List<SiteContent> others) =>
      SiteContent(
        home: site.home,
        services: site.services,
        projects: site.projects,
        projectsPage: site.projectsPage,
        team: site.team,
        contact: site.contact,
        vision: site.vision,
        announcement: site.announcement,
        community: site.community,
        updates: site.updates,
        notFound: site.notFound,
        pages: site.pages,
        sites: site.sites,
        wanted: site.wanted,
        drafts: site.drafts,
        locale: site.locale,
        translations: others,
        locales: locales,
      );
  return complete(main, [
    for (final site in translations) complete(site, const []),
  ]);
}

/// Reads the files of one language from [content].
SiteContent _load(
  Directory content, {
  required Directory assets,
  required String locale,
}) {
  final prefix = locale == defaultLocale ? 'content/' : 'content/$locale/';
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
    // A language folder is a site of its own, not pages of this one.
    if (locale == defaultLocale &&
        translationLocales.contains(relative.split('/').first)) {
      continue;
    }
    docs[relative] = _read(entity, '$prefix$relative');
  }

  _Doc take(String relative) =>
      docs.remove(relative) ??
      (throw ContentException('$prefix$relative: the file is missing.'));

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

  final homeDoc = take(
    'index.md',
  )..allow({'title', 'description', 'headline', 'statement', 'links', 'draft'});
  note(homeDoc);
  if (homeDoc.body.isEmpty) {
    homeDoc.fail('the lead text below the metadata is missing.');
  }
  final home = Home(
    title: homeDoc.need('title'),
    description: homeDoc.need('description'),
    headline: homeDoc.need('headline'),
    statement: homeDoc.need('statement'),
    leadHtml: homeDoc.html,
    links: homeDoc.links(own: true),
  );

  Section<T> section<T>(
    String folder,
    Set<String> keys,
    T Function(_Doc doc) item,
  ) {
    final index = take('$folder/index.md')..allow({'title', 'draft'});
    note(index);
    final items = takeItems(folder);
    for (final doc in items) {
      doc.allow({...keys, 'order', 'draft'});
      note(doc);
    }
    return Section(
      title: index.need('title'),
      items: [for (final doc in items) item(doc)],
    );
  }

  final services = section('_services', {
    'title',
  }, (doc) => Service(title: doc.need('title'), html: doc.html));
  final projects = section(
    '_projects',
    {'title', 'kind', 'url', 'icon'},
    (doc) => Product(
      slug: _slug(doc),
      title: doc.need('title'),
      kind: doc.need('kind'),
      url: doc.address('url') ?? doc.fail('the metadata `url` is missing.'),
      icon:
          doc.asset('icon', assets) ??
          doc.fail('the metadata `icon` is missing.'),
      html: doc.html,
    ),
  );
  final team = section(
    '_team',
    {'name', 'role', 'photo', 'links'},
    (doc) => Person(
      source: doc.source,
      name: doc.need('name'),
      role: doc.text('role'),
      photo: doc.asset('photo', assets),
      links: doc.links(),
      bioHtml: doc.html,
    ),
  );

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

  final products = {
    for (final product in projects.items) product.slug: product,
  };
  Product productOf(_Doc doc, String slug) =>
      products[slug] ??
      doc.fail('the product `$slug` has no file in _projects/.');

  Announcement? announcement;
  if (docs.remove('_announcement/index.md') case final doc?) {
    doc.allow({'label', 'title', 'product', 'button', 'draft'});
    note(doc);
    announcement = Announcement(
      label: doc.need('label'),
      title: doc.need('title'),
      product: productOf(doc, doc.need('product')),
      button: doc.need('button'),
      html: doc.html,
    );
  }

  Community? community;
  if (docs.remove('_community/index.md') case final doc?) {
    doc.allow({'title', 'button', 'address', 'image', 'draft'});
    note(doc);
    community = Community(
      title: doc.need('title'),
      button: doc.need('button'),
      address: doc.address('address'),
      image:
          doc.asset('image', assets) ??
          doc.fail('the metadata `image` is missing.'),
      html: doc.html,
    );
  }

  final notFoundDoc = take('404.md')..allow({'title', 'draft'});
  note(notFoundDoc);
  final notFound = ContentPage(
    path: '404',
    title: notFoundDoc.need('title'),
    html: notFoundDoc.html,
  );

  final sources = <String, String>{};

  /// Keeps [path] for [doc]. Two files cannot make the same page.
  void claim(String path, _Doc doc) {
    if (sources[path] case final other?) {
      doc.fail('this file and $other make the same page, /$path/.');
    }
    sources[path] = doc.source;
  }

  ContentPage page(String path, _Doc doc, {Set<String> keys = const {}}) {
    claim(path, doc);
    doc.allow({'title', 'description', 'nav', 'order', 'draft', ...keys});
    note(doc);
    return ContentPage(
      path: path,
      title: doc.need('title'),
      description: doc.text('description'),
      nav: doc.text('nav'),
      order: doc.order,
      html: doc.html,
    );
  }

  /// The picture in the metadata [key], with `<key>_dark` for the dark
  /// colors and its text in `<key>_alt`, or in `alt` for `image`.
  Picture? picture(_Doc doc, [String key = 'image']) {
    final light = doc.asset(key, assets);
    if (light == null) return null;
    return Picture(
      light: light,
      dark: doc.asset('${key}_dark', assets),
      alt: doc.need(key == 'image' ? 'alt' : '${key}_alt'),
    );
  }

  final projectsPage = page('projects', take('projects/index.md'));
  final vision = page('vision', take('vision.md'));

  Updates? updates;
  if (docs.keys.any((name) => name.startsWith('updates/'))) {
    final list = page('updates', take('updates/index.md'));
    final items = <Update>[];
    for (final doc in takeItems('updates')) {
      doc.allow({
        'title',
        'description',
        'author',
        'date',
        'cover',
        'cover_alt',
        'draft',
      });
      note(doc);
      final update = _update(doc, picture(doc, 'cover'));
      claim(update.path, doc);
      items.add(update);
    }
    items.sort((a, b) {
      final date = b.date.compareTo(a.date);
      return date != 0 ? date : a.slug.compareTo(b.slug);
    });
    updates = Updates(page: list, items: items);
  }

  final wanted = <String>[];

  /// The metadata `wanted`: a picture that does not exist yet.
  String? want(_Doc doc) {
    final text = doc.text('wanted');
    if (text != null) wanted.add('${doc.source} needs a picture: $text');
    return text;
  }

  /// The site of the product [slug], from `projects/<slug>/`.
  ProductSite productSite(String slug) {
    final root = 'projects/$slug';
    final index = take('$root/index.md');
    final product = productOf(index, slug);
    final home = page(
      root,
      index,
      keys: {
        'headline',
        'closing',
        'contributors',
        'image',
        'image_dark',
        'alt',
        'phone',
        'phone_dark',
        'phone_alt',
        'statement',
        'mark',
        'caption',
        'wanted',
      },
    );
    want(index);
    ContentPage own(String name) => page(
      '$root/${name.replaceFirst('/index', '')}',
      take('$root/$name.md'),
    );
    List<T> items<T>(
      String folder,
      Set<String> keys,
      T Function(_Doc doc) item,
    ) => [
      for (final doc in takeItems('$root/$folder'))
        item(
          doc
            ..allow({...keys, 'order', 'draft'})
            ..also(note),
        ),
    ];

    /// The metadata `demo`: a view of the demo.
    String? view(_Doc doc) {
      final text = doc.text('demo');
      if (text == null) return null;
      if (!text.startsWith(RegExp('[?#]'))) {
        doc.fail('`demo` must start with ? or #, such as "#sessions".');
      }
      if (doc.text('image') == null) {
        doc.fail(
          '`demo` needs an `image`, for a reader who cannot see the demo.',
        );
      }
      return text;
    }

    final features = items(
      '_features',
      {'title', 'image', 'image_dark', 'alt', 'demo', 'code', 'wanted'},
      (doc) => Feature(
        title: doc.need('title'),
        html: doc.html,
        picture: picture(doc),
        demo: view(doc),
        code: doc.text('code'),
        wanted: want(doc),
      ),
    );
    final platforms = items(
      '_platforms',
      {'title', 'group', 'icon', 'status', 'requirement', 'links'},
      (doc) {
        final status =
            PlatformStatus.values.asNameMap()[doc.need('status')] ??
            doc.fail('`status` must be available, beta, soon, or planned.');
        return ProductPlatform(
          slug: _slug(doc),
          title: doc.need('title'),
          group: doc.need('group'),
          icon:
              PlatformIcon.values.asNameMap()[doc.need('icon')] ??
              doc.fail(
                '`icon` must be one of: ${PlatformIcon.values.map((icon) => icon.name).join(', ')}.',
              ),
          status: status,
          requirement: switch (status) {
            PlatformStatus.available ||
            PlatformStatus.beta => doc.need('requirement'),
            _ => doc.text('requirement'),
          },
          links: doc.links(),
          html: doc.html,
        );
      },
    );
    final download = own('download');
    final demo = own('demo');
    final docsPage = own('docs/index');
    final guides = items('docs', {'title', 'description', 'group'}, (doc) {
      claim('$root/docs/${_slug(doc)}', doc);
      return Guide(
        slug: _slug(doc),
        title: doc.need('title'),
        description: doc.need('description'),
        group: doc.need('group'),
        html: doc.html,
      );
    });
    final changelog = own('changelog/index');
    final releases = [
      for (final doc in takeItems('$root/changelog')) _release(doc..also(note)),
    ];
    releases.sort((a, b) {
      final date = b.date.compareTo(a.date);
      return date != 0 ? date : a.platform.compareTo(b.platform);
    });
    final site = ProductSite(
      product: product,
      home: home,
      headline: index.need('headline'),
      closing: index.need('closing'),
      contributors:
          index.address('contributors') ??
          index.fail('the metadata `contributors` is missing.'),
      picture: picture(index) ?? index.fail('the metadata `image` is missing.'),
      phone:
          picture(index, 'phone') ??
          index.fail('the metadata `phone` is missing.'),
      statement: index.need('statement'),
      mark: index.text('mark'),
      caption: index.need('caption'),
      features: features,
      download: download,
      platforms: platforms,
      demo: demo,
      docs: docsPage,
      guides: guides,
      changelog: changelog,
      releases: releases,
      privacy: own('privacy'),
      terms: own('terms'),
    );
    for (final MapEntry(key: name, value: doc) in docs.entries) {
      if (name.startsWith('$root/')) {
        doc.fail('the site of a product knows no file with this name.');
      }
    }
    return site;
  }

  final sites = [
    for (final name in docs.keys.toList()..sort())
      if (name.split('/') case ['projects', final slug, 'index.md'])
        productSite(slug),
  ];

  // Every file that is left is a page of its own.
  final pages = <ContentPage>[];
  for (final doc in docs.values.toList()..sort(_byOrder)) {
    final relative = doc.source.substring(prefix.length);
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
    if (path.split('/') case ['projects', final slug, ...]) {
      productOf(doc, slug);
    }
    pages.add(page(path, doc));
  }

  final site = SiteContent(
    home: home,
    services: services,
    projects: projects,
    projectsPage: projectsPage,
    team: team,
    contact: contact,
    vision: vision,
    announcement: announcement,
    community: community,
    updates: updates,
    notFound: notFound,
    pages: pages,
    sites: sites,
    wanted: wanted,
    drafts: drafts..sort(),
    locale: locale,
  );
  final own = {for (final path in site.paths) '${site.base}/$path/'};
  for (final MapEntry(key: label, value: address) in home.links.entries) {
    if (address.startsWith('/') && !own.contains(address)) {
      homeDoc.fail(
        'the link `$label` goes to $address, which is not a page of this language.',
      );
    }
  }
  return site;
}
