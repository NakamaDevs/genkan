/// The content model of the site. `loader.dart` fills it from the Markdown
/// files in `content/`, and the views in `site.dart` show it.
library;

/// The home page, from `content/index.md`.
class Home {
  const Home({
    required this.title,
    required this.description,
    required this.headline,
    required this.leadHtml,
    this.links = const {},
  });

  /// The title of the browser tab.
  final String title;

  /// The description for search engines and link previews.
  final String description;
  final String headline;
  final String leadHtml;

  /// The links of the footer, label to address, in the order of the file.
  /// An address starts with `https://`, or is the path of a page, such as
  /// `/privacy/`.
  final Map<String, String> links;
}

/// A part of the home page, from a folder whose name starts with `_`. The
/// `index.md` of the folder gives [title] and [nav]. Each other file is one
/// of the [items].
class Section<T> {
  const Section({
    required this.title,
    required this.nav,
    this.items = const [],
  });

  final String title;

  /// The label of the link in the menu.
  final String nav;
  final List<T> items;
}

/// One thing that NakamaDevs does, from `content/_services/`.
class Service {
  const Service({required this.title, required this.html});

  final String title;
  final String html;
}

/// One product or open source project, from `content/_work/`.
class Product {
  const Product({
    required this.slug,
    required this.title,
    required this.kind,
    required this.url,
    required this.html,
  });

  /// The name of the file, such as `atode`. The page of the product is at
  /// `/projects/<slug>/`.
  final String slug;
  final String title;

  /// A short label, such as `App` or `Open source`.
  final String kind;

  /// The repository of the product.
  final String url;
  final String html;
}

/// One person of the team, from `content/_team/`.
class Person {
  const Person({
    required this.source,
    required this.name,
    this.role,
    this.photo,
    this.links = const {},
    this.bioHtml = '',
  });

  /// The file of this person, such as `content/_team/kei.md`.
  final String source;
  final String name;

  /// Null until the person supplies it.
  final String? role;

  /// A path below `web/`, such as `team/kei.jpg`. Null until the person
  /// supplies a photo. The card then shows the initials.
  final String? photo;

  /// Label to address, such as `GitHub` to an `https://` address.
  final Map<String, String> links;

  /// The text of the file. Empty until the person supplies it.
  final String bioHtml;

  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}

/// The contact part of the home page, from `content/_contact/index.md`.
class Contact {
  const Contact({
    required this.title,
    required this.nav,
    required this.button,
    required this.html,
    this.address,
  });

  final String title;
  final String nav;

  /// The label of the button.
  final String button;
  final String html;

  /// A `mailto:` or `https://` address. Null until the owner supplies it.
  final String? address;
}

/// The product that the home page announces, from
/// `content/_announcement/index.md`. A site without that file has no
/// announcement.
class Announcement {
  const Announcement({
    required this.label,
    required this.title,
    required this.product,
    required this.button,
    required this.html,
  });

  /// A short text above the title, such as `New`.
  final String label;
  final String title;
  final Product product;

  /// The label of the button in the hero.
  final String button;
  final String html;
}

/// The community part of the vision page, from `content/_community/index.md`.
/// A site without that file has no community part.
class Community {
  const Community({
    required this.title,
    required this.button,
    required this.image,
    required this.html,
    this.address,
  });

  final String title;

  /// The label of the button.
  final String button;

  /// A path below `web/`, such as `community.jpg`.
  final String image;
  final String html;

  /// An `https://` address. Null until the owner supplies it.
  final String? address;
}

/// A page of its own, from a Markdown file outside the `_` folders.
/// `content/about.md` and `content/about/index.md` both make `/about/`.
class ContentPage {
  const ContentPage({
    required this.path,
    required this.title,
    required this.html,
    this.description,
    this.nav,
    this.order = 0,
  });

  /// The address below the root, without slashes at the ends: `about`, or
  /// `legal/privacy`.
  final String path;
  final String title;
  final String? description;

  /// The label of the link in the menu. Null keeps the page out of the menu.
  final String? nav;
  final int order;
  final String html;
}

/// One dated article, from `content/updates/<date>-<slug>.md`.
class Update {
  const Update({
    required this.slug,
    required this.title,
    required this.author,
    required this.date,
    required this.html,
    this.description,
  });

  final String slug;
  final String title;
  final String author;
  final DateTime date;
  final String? description;
  final String html;

  /// The address below the start of the language: `updates/<slug>`.
  String get path => 'updates/$slug';
}

/// The articles, from `content/updates/`. A site without that folder has no
/// updates.
class Updates {
  const Updates({required this.page, required this.items});

  /// The list page, from `updates/index.md`.
  final ContentPage page;

  /// The articles, the newest first.
  final List<Update> items;
}

/// The language of the pages at the root of the site, from the files
/// directly in `content/`.
const defaultLocale = 'en';

/// The other languages. `content/es/` holds the Spanish files, and its
/// pages are below `/es/`.
const translationLocales = ['es'];

/// The content of the site in one language.
class SiteContent {
  const SiteContent({
    required this.home,
    required this.services,
    required this.work,
    required this.team,
    required this.contact,
    required this.vision,
    required this.notFound,
    this.announcement,
    this.community,
    this.updates,
    this.pages = const [],
    this.drafts = const [],
    this.locale = defaultLocale,
    this.translations = const [],
    this.locales = const {},
  });

  final Home home;
  final Section<Service> services;
  final Section<Product> work;
  final Section<Person> team;
  final Contact contact;

  /// The page with the plan, the team, and the community part, from
  /// `vision.md`.
  final ContentPage vision;

  /// Null when the content has no `_announcement/index.md`.
  final Announcement? announcement;

  /// Null when the content has no `updates/` folder.
  final Updates? updates;

  /// Null when the content has no `_community/index.md`.
  final Community? community;

  /// The page for an address that does not exist, from `404.md`.
  final ContentPage notFound;
  final List<ContentPage> pages;

  /// The files with `draft: true`: texts that their writer marked as not
  /// final.
  final List<String> drafts;

  /// The language of these texts, such as `en` or `es`.
  final String locale;

  /// The same site in each other language. Only the content of the
  /// [defaultLocale] has translations.
  final List<SiteContent> translations;

  /// Each language of the site, this one included, with the paths of its
  /// pages. A page uses it to link to itself in another language.
  final Map<String, Set<String>> locales;

  /// The start of each address of this language: empty for the
  /// [defaultLocale], `/es` for Spanish.
  String get base => locale == defaultLocale ? '' : '/$locale';

  /// The folder of these files, for a message.
  String get folder => locale == defaultLocale ? 'content' : 'content/$locale';

  /// The path of each page of this language, but the home page and the
  /// not-found page.
  Set<String> get paths => {
    vision.path,
    if (updates case final updates?) ...{
      updates.page.path,
      for (final update in updates.items) update.path,
    },
    for (final page in pages) page.path,
  };

  /// Where a link to [product] goes: its own page, or its repository when
  /// it has no page.
  String addressOf(Product product) {
    final path = 'projects/${product.slug}';
    return pages.any((page) => page.path == path)
        ? '$base/$path/'
        : product.url;
  }

  /// The content in each language, the [defaultLocale] first.
  List<SiteContent> get all => [this, ...translations];

  /// What the content still lacks, in each language. The build command
  /// prints this list. It does not stop a build: a release page leaves a
  /// missing part out.
  List<String> get openItems => [
    for (final file in drafts) '$file has `draft: true`.',
    if (contact.address == null) '$folder/_contact/index.md has no `address`.',
    if (community case Community(address: null))
      '$folder/_community/index.md has no `address`.',
    for (final person in team.items) ...[
      if (person.role == null) '${person.source} has no `role`.',
      if (person.photo == null) '${person.source} has no `photo`.',
      if (person.bioHtml.isEmpty)
        '${person.source} has no bio text below the metadata.',
    ],
    for (final translation in translations) ...translation.openItems,
  ];
}
