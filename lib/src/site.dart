import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:shadcn_jaspr/shadcn_jaspr.dart';

import 'content.dart';

part 'frames.dart';
part 'product.dart';
part 'projects.dart';
part 'updates.dart';
part 'vision.dart';

Component _t(String value) => Component.text(value);

const _wrap = 'mx-auto w-full max-w-6xl px-6';

/// The heading of a part of a page.
const _sectionTitle =
    'text-2xl leading-[1.15] font-medium tracking-[-0.02em] text-balance '
    'sm:text-[1.75rem]';

/// The heading of a page.
const _pageTitle =
    'rise text-4xl leading-[1.05] font-medium tracking-[-0.03em] text-balance '
    'sm:text-[3.25rem]';

/// The text next to a heading: the same size, in gray.
const _sideText = 'text-lg leading-snug text-muted-foreground sm:text-[1.3rem]';

/// Panels with a small space between them and the edge of the page.
const _mosaic = 'grid gap-1.5 px-1.5';

/// One panel of a [_mosaic].
const _panel = 'relative isolate overflow-hidden rounded-xl';

/// The address of the public site. A link preview needs a complete address
/// for its image.
const _origin = 'https://nakamadevs.com';

/// The ND mark: a drawing in the page, so it takes the color of the text
/// around it and follows the light and dark colors.
const _mark =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" class="size-6" aria-hidden="true"><mask id="nd-mark"><rect width="64" height="64" fill="#fff"/><polygon points="43.99,20.27 49.68,20.27 52.93,25.3 49.98,38.7 44.52,43.73 38.83,43.73" fill="#000"/><line x1="1.21" y1="46.74" x2="64.86" y2="30.99" stroke="#000" stroke-width="3.02"/></mask><g fill="currentColor" mask="url(#nd-mark)"><polygon points="11.81,14.24 18.18,14.24 10.37,49.76 4.0,49.76"/><polygon points="11.81,14.24 20.19,14.24 26.78,49.76 18.41,49.76"/><polygon points="28.23,14.24 34.59,14.24 26.78,49.76 20.42,49.76"/><polygon points="38.61,14.24 53.69,14.24 60.0,23.62 56.31,40.38 45.88,49.76 30.8,49.76"/></g></svg>';

/// The sun and the moon of the color switch, from the Lucide icons (ISC
/// license). The stylesheet shows the one that names the colors to get.
const _sun =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="hidden size-4 dark:block" aria-hidden="true"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.93 4.93l1.41 1.41M17.66 17.66l1.41 1.41M2 12h2M20 12h2M6.34 17.66l-1.41 1.41M19.07 4.93l-1.41 1.41"/></svg>';
const _moon =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" class="size-4 dark:hidden" aria-hidden="true"><path d="M12 3a6 6 0 0 0 9 9 9 9 0 1 1-9-9Z"/></svg>';

/// The words of the site that are not in a content file, in one language.
class _Words {
  const _Words({
    required this.name,
    required this.nakama,
    required this.seeProjects,
    required this.readVision,
    required this.meetTeam,
    required this.previousArticle,
    required this.allArticles,
    required this.date,
    required this.product,
    required this.goHome,
    required this.draft,
    required this.roleToCome,
    required this.bioToCome,
    required this.portraitOf,
    required this.contactToCome,
    required this.communityToCome,
    required this.mainMenu,
    required this.openMenu,
    required this.home,
    required this.colors,
  });

  /// The name of the language, in that language.
  final String name;
  final String nakama;
  final String seeProjects;
  final String readVision;
  final String meetTeam;
  final String previousArticle;
  final String allArticles;

  /// A date as a reader of the language writes it.
  final String Function(DateTime date) date;
  final _ProductWords product;
  final String goHome;
  final String draft;
  final String roleToCome;
  final String bioToCome;
  final String portraitOf;
  final String contactToCome;
  final String communityToCome;
  final String mainMenu;
  final String openMenu;
  final String home;
  final String colors;

  static const _all = {
    'en': _Words(
      name: 'English',
      nakama: 'nakama: companions',
      seeProjects: 'See our projects',
      readVision: 'Read our vision',
      meetTeam: 'Meet the team',
      previousArticle: 'Previous article',
      allArticles: 'All articles',
      date: _englishDate,
      product: _ProductWords.english,
      goHome: 'Go to the home page',
      draft:
          'Draft. Some texts and photos are placeholders. Not for publication.',
      roleToCome: 'Role to come',
      bioToCome: 'A short bio comes here.',
      portraitOf: 'Portrait of',
      contactToCome: 'Contact address to come',
      communityToCome: 'Community address to come',
      mainMenu: 'Main',
      openMenu: 'Menu',
      home: 'NakamaDevs, home',
      colors: 'Change between light and dark colors',
    ),
    'es': _Words(
      name: 'Español',
      nakama: 'nakama: compañeros',
      seeProjects: 'Ver nuestros proyectos',
      readVision: 'Lee nuestra visión',
      meetTeam: 'Conoce al equipo',
      previousArticle: 'Artículo anterior',
      allArticles: 'Todos los artículos',
      date: _spanishDate,
      product: _ProductWords.spanish,
      goHome: 'Ir a la página de inicio',
      draft: 'Borrador. Algunos textos y fotos son provisionales. No publicar.',
      roleToCome: 'Rol pendiente',
      bioToCome: 'Aquí va una biografía corta.',
      portraitOf: 'Retrato de',
      contactToCome: 'Dirección de contacto pendiente',
      communityToCome: 'Dirección de la comunidad pendiente',
      mainMenu: 'Principal',
      openMenu: 'Menú',
      home: 'NakamaDevs, inicio',
      colors: 'Cambiar entre colores claros y oscuros',
    ),
  };

  static _Words of(String locale) => _all[locale]!;
}

/// One HTML document of the site: the head, the menu, [children], and the
/// footer. A page works with no JavaScript. Its one script, `theme.js`,
/// serves the color switch.
///
/// [path] is the address of the page below the start of its language:
/// empty for the home page, null for the not-found page. The head names
/// the same page in each other language.
///
/// With [draft] the page shows a banner and asks search engines not to
/// index it. A release build has no draft page (see `build.dart`).
/// The stylesheet and the icon have absolute addresses, so a page at any
/// depth finds them.
class _Shell extends StatelessComponent {
  const _Shell(
    this.content, {
    required this.title,
    required this.description,
    required this.draft,
    required this.children,
    required this.path,
    this.index = true,
    this.product,
  });

  final SiteContent content;
  final String? path;
  final String title;
  final String? description;
  final bool draft;

  /// The product that the page belongs to. The page then has the menu and
  /// the closing part of the product.
  final ProductSite? product;

  /// False for a page that search engines must not list.
  final bool index;
  final List<Component> children;

  @override
  Component build(BuildContext context) => Document(
    title: title,
    lang: content.locale,
    meta: {
      'description': ?description,
      'color-scheme': 'light dark',
      if (draft)
        'robots': 'noindex, nofollow'
      else if (!index)
        'robots': 'noindex',
    },
    head: [
      // In the head and not deferred: it sets a stored color selection
      // before the first paint.
      script(src: '/theme.js'),
      link(rel: 'stylesheet', href: '/styles.css'),
      if (path == 'projects/amanuensis')
        link(rel: 'stylesheet', href: '/projects/amanuensis/amanu.css'),
      // The same page in each language, when more than one has it.
      if (_alternates(content, path) case final pages when pages.length > 1)
        for (final MapEntry(key: locale, value: address) in pages.entries)
          link(
            rel: 'alternate',
            href: '$_origin$address',
            attributes: {'hreflang': locale},
          ),
      link(rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg'),
      link(
        rel: 'icon',
        href: '/favicon.ico',
        attributes: const {'sizes': '32x32'},
      ),
      link(rel: 'apple-touch-icon', href: '/apple-touch-icon.png'),
      // What a chat or a social site shows for a link to the page.
      meta(attributes: {'property': 'og:title', 'content': title}),
      if (description case final text?)
        meta(attributes: {'property': 'og:description', 'content': text}),
      meta(attributes: const {'property': 'og:type', 'content': 'website'}),
      meta(
        attributes: const {
          'property': 'og:image',
          'content': '$_origin/og-image.png',
        },
      ),
      meta(name: 'twitter:card', content: 'summary_large_image'),
    ],
    body: div(classes: 'flex min-h-screen flex-col', [
      if (draft) _DraftBanner(_Words.of(content.locale)),
      _TopBar(content, path),
      if (product case final site?) _ProductBar(content, site, path),
      main_(classes: 'flex-1', children),
      if (product case final site?) _ProductClosing(content, site, path),
      _Foot(content.home.links),
    ]),
  );
}

/// The address of the page at [path] in each language that has it. The
/// not-found page, with a null [path], has no address.
Map<String, String> _alternates(SiteContent content, String? path) => {
  if (path != null)
    for (final MapEntry(key: locale, value: pages) in content.locales.entries)
      if (path.isEmpty || pages.contains(path))
        locale:
            '${locale == defaultLocale ? '' : '/$locale'}/'
            '${path.isEmpty ? '' : '$path/'}',
};

/// The home page: the hero, the product announcement when the content has
/// one, the beliefs, the projects, a link to the team, and the contact part.
class HomePage extends StatelessComponent {
  const HomePage(this.content, {required this.draft, super.key});

  final SiteContent content;
  final bool draft;

  @override
  Component build(BuildContext context) => _Shell(
    content,
    title: content.home.title,
    description: content.home.description,
    draft: draft,
    path: '',
    children: [
      // The first screen: the company and the product, side by side.
      div(
        classes:
            '$_mosaic lg:min-h-[min(calc(100svh-4rem),54rem)] '
            '${content.announcement == null ? '' : 'lg:grid-cols-[2fr_3fr]'}',
        attributes: const {'data-test': 'first-screen'},
        [
          _Hero(content),
          if (content.announcement case final announcement?)
            _AnnouncementPart(content, announcement),
        ],
      ),
      div(classes: '$_mosaic mt-1.5 lg:grid-cols-2', [
        _Statement(content.home.statement),
        _Services(content.services),
      ]),
      _ProjectsPart(content),
      div(classes: '$_mosaic mt-1.5 lg:grid-cols-2', [
        _TeamLink(content),
        _ContactPart(content.contact, _Words.of(content.locale), draft: draft),
      ]),
    ],
  );
}

/// A page of its own: the title and the text of one Markdown file.
class TextPage extends StatelessComponent {
  const TextPage(this.content, this.page, {required this.draft, super.key});

  final SiteContent content;
  final ContentPage page;
  final bool draft;

  @override
  Component build(BuildContext context) => _Shell(
    content,
    title: '${page.title} | NakamaDevs',
    description: page.description,
    draft: draft,
    path: page.path,
    children: [
      if (page.path == 'projects/amanuensis')
        RawText(page.html)
      else
        _Article(title: page.title, html: page.html),
    ],
  );
}

/// The title and the text of a page, in one narrow column. [before] shows
/// above the title and [after] below the text.
class _Article extends StatelessComponent {
  const _Article({
    required this.title,
    required this.html,
    this.before = const [],
    this.after = const [],
  });

  final String title;
  final String html;
  final List<Component> before;
  final List<Component> after;

  @override
  Component build(BuildContext context) =>
      article(classes: '$_wrap max-w-3xl! py-20 sm:py-28', [
        ...before,
        h1(classes: 'mt-3 $_pageTitle', [_t(title)]),
        if (html.isNotEmpty) div(classes: 'prose mt-8', [RawText(html)]),
        ...after,
      ]);
}

/// The page that the host serves for an address that does not exist.
class NotFoundPage extends StatelessComponent {
  const NotFoundPage(this.content, {required this.draft, super.key});

  final SiteContent content;
  final bool draft;

  @override
  Component build(BuildContext context) => _Shell(
    content,
    title: '${content.notFound.title} | NakamaDevs',
    description: null,
    draft: draft,
    path: null,
    index: false,
    children: [
      section(classes: '$_wrap py-24', [
        p(classes: 'font-mono text-sm text-muted-foreground', [_t('404')]),
        h1(classes: 'mt-4 $_pageTitle', [_t(content.notFound.title)]),
        if (content.notFound.html.isNotEmpty)
          div(classes: 'prose mt-6', [RawText(content.notFound.html)]),
        p(classes: 'mt-8', [
          LinkButton(
            _Words.of(content.locale).goHome,
            href: '${content.base}/',
          ),
        ]),
      ]),
    ],
  );
}

/// A link that looks like the shadcn button. `ShadButton` makes a
/// `<button>`, which cannot be a link, so this has the same classes on an
/// `<a>`, as shadcn/ui does with `asChild`.
class LinkButton extends StatelessComponent {
  const LinkButton(
    this.label, {
    required this.href,
    this.outline = false,
    this.large = false,
    super.key,
  });

  final String label;
  final String href;
  final bool outline;
  final bool large;

  static const _base =
      'inline-flex shrink-0 items-center justify-center gap-2 rounded-full '
      'text-sm font-medium whitespace-nowrap transition-all outline-none '
      'focus-visible:border-ring focus-visible:ring-[3px] '
      'focus-visible:ring-ring/50';
  static const _default =
      'bg-primary text-primary-foreground hover:bg-primary/90';
  static const _outline =
      'border bg-background shadow-xs hover:bg-accent '
      'hover:text-accent-foreground dark:border-input dark:bg-input/30 '
      'dark:hover:bg-input/50';

  @override
  Component build(BuildContext context) => a(
    href: href,
    classes: cn([
      _base,
      outline ? _outline : _default,
      large ? 'h-11 px-7 text-base' : 'h-9 px-4 py-2',
    ]),
    attributes: {
      'data-slot': 'button',
      if (href.startsWith('https://')) 'rel': 'noopener',
    },
    [_t(label)],
  );
}

class _DraftBanner extends StatelessComponent {
  const _DraftBanner(this.words);

  final _Words words;

  @override
  Component build(BuildContext context) => p(
    classes:
        'bg-brand-yellow px-6 py-2 text-center text-sm font-medium text-ink',
    attributes: const {'data-test': 'draft', 'role': 'note'},
    [_t(words.draft)],
  );
}

class _TopBar extends StatelessComponent {
  const _TopBar(this.content, this.path);

  final SiteContent content;

  /// The address of the page. See [_Shell.path].
  final String? path;

  /// The mark of the menu for a phone, from the Lucide icons (ISC license).
  static const _lines =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" class="size-5" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>';

  /// The links of the menu. They are the same on every page.
  Component _links(String classes) => ul(classes: classes, [
    for (final (label, page) in content.menu)
      li([
        a(
          href: '${content.base}/${page.path}/',
          classes:
              'text-muted-foreground transition-colors hover:text-foreground '
              'aria-[current]:text-foreground',
          attributes: _current(path, page.path),
          [_t(label)],
        ),
      ]),
  ]);

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale);
    final base = content.base;
    final here = _alternates(content, path);
    return header(classes: 'sticky top-0 z-20 bg-background/85 backdrop-blur', [
      nav(
        classes: 'flex h-14 items-center gap-1 px-6 sm:gap-2 sm:px-10',
        attributes: {'aria-label': words.mainMenu},
        [
          a(
            href: '$base/',
            classes:
                'mr-auto flex items-center gap-2 text-base font-semibold '
                'tracking-tight',
            attributes: {'aria-label': words.home},
            [
              span(
                classes:
                    'flex size-8 items-center justify-center rounded-md '
                    'bg-primary text-base text-primary-foreground',
                const [RawText(_mark)],
              ),
              // A narrow phone has room for the mark only.
              span(classes: 'hidden min-[26rem]:inline', [_t('NakamaDevs')]),
            ],
          ),
          div(
            classes: 'hidden md:block',
            attributes: const {'data-test': 'menu'},
            [_links('mr-4 flex gap-8 text-sm font-medium')],
          ),
          // Each other language: the same page, or its home page.
          for (final locale in content.locales.keys)
            if (locale != content.locale)
              a(
                href:
                    here[locale] ??
                    '${locale == defaultLocale ? '' : '/$locale'}/',
                classes:
                    'inline-flex size-9 items-center justify-center '
                    'rounded-md text-sm font-semibold '
                    'text-muted-foreground transition-colors '
                    'hover:bg-accent hover:text-accent-foreground',
                attributes: {
                  'data-test': 'language',
                  'hreflang': locale,
                  'lang': locale,
                  'aria-label': _Words.of(locale).name,
                },
                [_t(locale.toUpperCase())],
              ),
          // `theme.js` finds the switch by this attribute.
          span(
            classes: 'inline-flex',
            attributes: const {'data-theme-toggle': ''},
            [
              ShadButton(
                variant: ButtonVariant.ghost,
                size: ButtonSize.icon,
                className: 'text-muted-foreground',
                [
                  const RawText(_sun),
                  const RawText(_moon),
                  span(classes: 'sr-only', [_t(words.colors)]),
                ],
              ),
            ],
          ),
          LinkButton(content.contact.nav, href: '$base/#contact'),
          // A phone has no room for the links. This opens them with no
          // script. It holds pages only: a link to a part of the same
          // page would leave it open.
          Component.element(
            tag: 'details',
            classes: 'md:hidden',
            children: [
              Component.element(
                tag: 'summary',
                classes:
                    'flex size-9 cursor-pointer list-none items-center '
                    'justify-center rounded-md hover:bg-accent '
                    '[&::-webkit-details-marker]:hidden',
                attributes: {'aria-label': words.openMenu},
                children: const [RawText(_lines)],
              ),
              div(
                classes:
                    'absolute inset-x-0 top-full border-b bg-background '
                    'shadow-lg',
                [
                  _links(
                    'grid gap-5 px-6 py-8 text-3xl font-medium '
                    'tracking-tight',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ]);
  }
}

/// The mark of a menu link: `page` for the page itself, and `true` for a
/// page below it, such as an article in the updates.
Map<String, String> _current(String? path, String target) => {
  if (path == target)
    'aria-current': 'page'
  else if (path != null && path.startsWith('$target/'))
    'aria-current': 'true',
};

class _Hero extends StatelessComponent {
  const _Hero(this.content);

  final SiteContent content;

  Home get home => content.home;
  _Words get words => _Words.of(content.locale);

  @override
  Component build(BuildContext context) => section(
    id: 'top',
    classes: '$_panel flex flex-col gap-10 bg-muted p-6 sm:p-10',
    [
      div(classes: 'rise', [
        ShadBadge(
          variant: BadgeVariant.outline,
          className: 'px-3 py-1 text-sm',
          [
            span(attributes: const {'lang': 'ja'}, [_t('仲間')]),
            _t(words.nakama),
          ],
        ),
        h1(
          classes:
              'mt-6 text-3xl leading-[1.1] font-medium tracking-[-0.025em] '
              'text-balance sm:text-4xl',
          [_t(home.headline)],
        ),
        div(
          classes:
              'mt-1 max-w-md text-xl leading-snug text-muted-foreground '
              'sm:text-2xl',
          [RawText(home.leadHtml)],
        ),
      ]),
      // Three tiles: the two people, each with a cat, and the ND mark.
      img(
        src: '/hero.webp',
        alt: '',
        width: 600,
        height: 600,
        // A screen with two pixels for each point gets the larger file.
        attributes: const {'srcset': '/hero.webp 1x, /hero-2x.webp 2x'},
        classes: 'rise rise-late my-auto w-full max-w-xs sm:max-w-sm',
      ),
      p(classes: 'flex flex-wrap gap-2', [
        // The product panel next to this one has its own button.
        if (content.announcement == null)
          LinkButton(words.seeProjects, href: '${content.base}/projects/'),
        LinkButton(
          words.readVision,
          href: '${content.base}/vision/',
          outline: content.announcement == null,
        ),
      ]),
    ],
  );
}

/// The product announcement: a panel with the product in its devices, when
/// it has a site.
class _AnnouncementPart extends StatelessComponent {
  const _AnnouncementPart(this.content, this.announcement);

  final SiteContent content;
  final Announcement announcement;

  @override
  Component build(BuildContext context) {
    final address = content.addressOf(announcement.product);
    final site = content.siteOf(announcement.product);
    return section(id: 'announcement', classes: 'flex scroll-mt-16', [
      _Stage(classes: 'flex w-full flex-col rounded-xl p-6 sm:p-10', [
        div(classes: 'rise flex items-center gap-3 text-sm font-medium', [
          img(
            src: '/${announcement.product.icon}',
            alt: '',
            classes: 'size-12',
          ),
          _t(announcement.label),
        ]),
        h2(
          classes:
              'mt-6 text-3xl leading-[1.1] font-medium tracking-[-0.025em] '
              'text-balance sm:text-4xl',
          [_t(announcement.title)],
        ),
        if (announcement.html.isNotEmpty)
          div(classes: 'mt-1 max-w-xl text-xl leading-snug sm:text-2xl', [
            RawText(announcement.html),
          ]),
        p(classes: 'mt-6', [LinkButton(announcement.button, href: address)]),
        if (site != null)
          // The devices go below the edge of the panel.
          div(classes: 'rise rise-late mt-auto pt-12 sm:pl-[8%]', [
            div(classes: '-mb-12 sm:-mb-20', [_Devices(site)]),
          ]),
      ]),
    ]);
  }
}

/// [text] with its first sentence strong and the next ones quieter.
class _TwoTone extends StatelessComponent {
  const _TwoTone(this.text, {this.lines = false});

  final String text;

  /// True to start a new line after the first sentence.
  final bool lines;

  static final _first = RegExp(r'^(.+?[.!?])\s+(.+)$', dotAll: true);

  @override
  Component build(BuildContext context) => switch (_first.firstMatch(text)) {
    final match? => Component.fragment([
      _t('${match[1]} '),
      span(classes: lines ? 'block opacity-65' : 'opacity-65', [_t(match[2]!)]),
    ]),
    null => _t(text),
  };
}

/// One sentence in a dark panel. [mark] is a large sign behind it.
class _Statement extends StatelessComponent {
  const _Statement(this.text, {this.mark});

  final String text;
  final String? mark;

  @override
  Component build(BuildContext context) => section(
    id: 'statement',
    classes:
        '$_panel night flex min-h-[24rem] p-6 text-white sm:p-10 '
        '${mark == null ? 'items-end' : 'lg:min-h-[44rem]'}',
    [
      if (mark case final mark?)
        // A drawing made of letters: the statement gives its meaning.
        div(
          classes:
              'absolute right-[2%] -bottom-[0.12em] -z-10 '
              'text-[40vw] leading-none font-black whitespace-nowrap '
              'text-white/10 select-none lg:text-[27vw]',
          attributes: const {'aria-hidden': 'true', 'lang': 'ja'},
          [_t(mark)],
        ),
      p(
        classes:
            'max-w-2xl text-3xl leading-[1.12] font-medium '
            'tracking-[-0.025em] text-balance sm:text-[2.75rem]',
        [_TwoTone(text)],
      ),
    ],
  );
}

/// The names of the team, with a link to the large tiles on the vision page.
class _TeamLink extends StatelessComponent {
  const _TeamLink(this.content);

  final SiteContent content;

  @override
  Component build(BuildContext context) => section(
    id: 'team',
    classes:
        '$_panel flex min-h-[22rem] scroll-mt-16 flex-col justify-between '
        'gap-10 bg-muted p-6 sm:p-10',
    [
      h2(classes: _sectionTitle, [_t(content.team.title)]),
      div(classes: 'flex flex-wrap items-end justify-between gap-8', [
        ul(classes: 'flex flex-wrap gap-x-8 gap-y-4', [
          for (final person in content.team.items)
            li(classes: 'grid gap-3 text-lg font-medium', [
              ShadAvatar(className: 'size-20! rounded-xl!', [
                if (person.photo case final photo?)
                  // The name is next to the picture.
                  ShadAvatarImage(
                    src: photo,
                    alt: '',
                    className: 'object-cover',
                  )
                else
                  ShadAvatarFallback([_t(person.initials)]),
              ]),
              _t(person.name),
            ]),
        ]),
        LinkButton(
          _Words.of(content.locale).meetTeam,
          href: '${content.base}/vision/#team',
          outline: true,
        ),
      ]),
    ],
  );
}

/// The beliefs: one panel with a short text for each.
class _Services extends StatelessComponent {
  const _Services(this.part);

  final Section<Service> part;

  static const _tones = [
    'bg-brand-coral',
    'bg-brand-yellow',
    'bg-brand-mint',
    'bg-primary',
  ];

  @override
  Component build(BuildContext context) => section(
    id: 'services',
    classes:
        '$_panel flex scroll-mt-16 flex-col justify-between gap-16 bg-muted '
        'p-6 sm:p-10',
    [
      h2(classes: _sectionTitle, [_t(part.title)]),
      ul(classes: 'grid gap-x-8 gap-y-10 sm:grid-cols-2', [
        for (final (index, service) in part.items.indexed)
          li([
            span(
              classes:
                  'mb-4 block size-3 rounded-full '
                  '${_tones[index % _tones.length]}',
              attributes: const {'aria-hidden': 'true'},
              [],
            ),
            h3(classes: 'text-lg font-medium', [_t(service.title)]),
            div(classes: 'mt-1 text-muted-foreground', [RawText(service.html)]),
          ]),
      ]),
    ],
  );
}

class _ContactPart extends StatelessComponent {
  const _ContactPart(this.contact, this.words, {required this.draft});

  final Contact contact;
  final _Words words;

  /// True to show a note while the address is missing. A release page
  /// shows the title and the text only.
  final bool draft;

  @override
  Component build(BuildContext context) => section(
    id: 'contact',
    classes: '$_panel scroll-mt-16 bg-primary text-primary-foreground',
    [
      div(classes: 'flex h-full min-h-[22rem] flex-col p-6 sm:p-10', [
        h2(classes: _sectionTitle, [_t(contact.title)]),
        if (contact.html.isNotEmpty)
          div(classes: 'text-2xl leading-[1.15] opacity-70 sm:text-[1.75rem]', [
            RawText(contact.html),
          ]),
        if (contact.address != null || draft)
          p(classes: 'mt-auto pt-10', [
            if (contact.address case final address?)
              a(
                href: address,
                classes:
                    'inline-flex h-11 items-center justify-center rounded-full '
                    'bg-background px-7 text-base font-medium text-foreground '
                    'transition-all hover:bg-background/90',
                attributes: const {'data-slot': 'button'},
                [_t(contact.button)],
              )
            else
              ShadBadge(
                variant: BadgeVariant.outline,
                className: 'border-primary-foreground/40! px-4 py-2 text-sm text-primary-foreground!',
                [
                  span(
                    attributes: const {'data-test': 'contact-missing'},
                    [_t(words.contactToCome)],
                  ),
                ],
              ),
          ]),
      ]),
    ],
  );
}

class _Foot extends StatelessComponent {
  const _Foot(this.links);

  /// Label to address, from `content/index.md`.
  final Map<String, String> links;

  @override
  Component build(BuildContext context) => footer([
    div(
      classes:
          'flex flex-wrap items-center justify-between gap-x-10 gap-y-4 px-6 sm:px-10 '
          'py-8 text-sm text-muted-foreground',
      [
        p([_t('NakamaDevs')]),
        if (links.isNotEmpty)
          p(classes: 'flex flex-wrap gap-x-6 gap-y-2', [
            for (final MapEntry(key: label, value: address) in links.entries)
              a(
                href: address,
                classes: 'font-medium hover:text-foreground',
                attributes: {
                  if (address.startsWith('https://')) 'rel': 'noopener',
                },
                [_t(label)],
              ),
          ]),
      ],
    ),
  ]);
}
