import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:shadcn_jaspr/shadcn_jaspr.dart';

import 'content.dart';

Component _t(String value) => Component.text(value);

const _wrap = 'mx-auto w-full max-w-6xl px-6';
const _sectionTitle = 'text-3xl font-extrabold tracking-tight sm:text-4xl';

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
    required this.seeWork,
    required this.meetTeam,
    required this.goHome,
    required this.draft,
    required this.roleToCome,
    required this.bioToCome,
    required this.portraitOf,
    required this.contactToCome,
    required this.communityToCome,
    required this.mainMenu,
    required this.home,
    required this.colors,
  });

  /// The name of the language, in that language.
  final String name;
  final String nakama;
  final String seeWork;
  final String meetTeam;
  final String goHome;
  final String draft;
  final String roleToCome;
  final String bioToCome;
  final String portraitOf;
  final String contactToCome;
  final String communityToCome;
  final String mainMenu;
  final String home;
  final String colors;

  static const _all = {
    'en': _Words(
      name: 'English',
      nakama: 'nakama: companions',
      seeWork: 'See our work',
      meetTeam: 'Meet the team',
      goHome: 'Go to the home page',
      draft:
          'Draft. Some texts and photos are placeholders. Not for publication.',
      roleToCome: 'Role to come',
      bioToCome: 'A short bio comes here.',
      portraitOf: 'Portrait of',
      contactToCome: 'Contact address to come',
      communityToCome: 'Community address to come',
      mainMenu: 'Main',
      home: 'NakamaDevs, home',
      colors: 'Change between light and dark colors',
    ),
    'es': _Words(
      name: 'Español',
      nakama: 'nakama: compañeros',
      seeWork: 'Ver nuestro trabajo',
      meetTeam: 'Conoce al equipo',
      goHome: 'Ir a la página de inicio',
      draft: 'Borrador. Algunos textos y fotos son provisionales. No publicar.',
      roleToCome: 'Rol pendiente',
      bioToCome: 'Aquí va una biografía corta.',
      portraitOf: 'Retrato de',
      contactToCome: 'Dirección de contacto pendiente',
      communityToCome: 'Dirección de la comunidad pendiente',
      mainMenu: 'Principal',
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
  });

  final SiteContent content;
  final String? path;
  final String title;
  final String? description;
  final bool draft;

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
      main_(classes: 'flex-1', children),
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

/// The home page: the hero, the four parts, and the community part when
/// the content has one.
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
      _Hero(content),
      _Services(content.services),
      _Work(content.work),
      _Team(content, draft: draft),
      if (content.community case final community?)
        _CommunityPart(community, _Words.of(content.locale), draft: draft),
      _ContactPart(content.contact, _Words.of(content.locale), draft: draft),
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
      article(classes: '$_wrap max-w-3xl! py-20', [
        h1(
          classes:
              'text-4xl font-extrabold tracking-tight text-balance sm:text-5xl',
          [_t(page.title)],
        ),
        if (page.html.isNotEmpty)
          div(classes: 'prose mt-8', [RawText(page.html)]),
      ]),
    ],
  );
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
        h1(classes: 'mt-4 text-5xl font-extrabold tracking-tight', [
          _t(content.notFound.title),
        ]),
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
      'inline-flex shrink-0 items-center justify-center gap-2 rounded-md '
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
      large ? 'h-11 rounded-md px-7 text-base' : 'h-9 px-4 py-2',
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

  static const _navLink =
      'hidden text-sm font-medium text-muted-foreground transition-colors '
      'hover:text-foreground sm:inline';

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale);
    final base = content.base;
    final here = _alternates(content, path);
    return header(
      classes: 'sticky top-0 z-10 border-b bg-background/85 backdrop-blur',
      [
        div(classes: '$_wrap flex h-16 items-center justify-between', [
          a(
            href: '$base/',
            classes:
                'flex items-center gap-2 text-lg font-extrabold tracking-tight',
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
          // The parts of the home page, then each page that has a `nav`
          // label, then the two switches and the contact button.
          nav(
            classes: 'flex items-center gap-2 sm:gap-6',
            attributes: {'aria-label': words.mainMenu},
            [
              a(href: '$base/#services', classes: _navLink, [
                _t(content.services.nav),
              ]),
              a(href: '$base/#work', classes: _navLink, [_t(content.work.nav)]),
              a(href: '$base/#team', classes: _navLink, [_t(content.team.nav)]),
              for (final page in content.pages)
                if (page.nav case final label?)
                  a(href: '$base/${page.path}/', classes: _navLink, [
                    _t(label),
                  ]),
              div(classes: 'flex items-center', [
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
              ]),
              LinkButton(content.contact.nav, href: '$base/#contact'),
            ],
          ),
        ]),
      ],
    );
  }
}

class _Hero extends StatelessComponent {
  const _Hero(this.content);

  final SiteContent content;

  Home get home => content.home;
  _Words get words => _Words.of(content.locale);

  @override
  Component build(
    BuildContext context,
  ) => section(id: 'top', classes: 'relative overflow-hidden border-b', [
    div(
      classes:
          '$_wrap grid gap-12 py-20 sm:py-28 lg:grid-cols-[3fr_2fr] lg:items-center',
      [
        div([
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
                'mt-6 text-5xl leading-[1.02] font-extrabold tracking-tighter '
                'text-balance sm:text-7xl',
            [_t(home.headline)],
          ),
          div(
            classes: 'mt-6 max-w-xl text-lg text-muted-foreground sm:text-xl',
            [RawText(home.leadHtml)],
          ),
          p(classes: 'mt-10 flex flex-wrap gap-3', [
            LinkButton(
              words.seeWork,
              href: '${content.base}/#work',
              large: true,
            ),
            LinkButton(
              words.meetTeam,
              href: '#team',
              outline: true,
              large: true,
            ),
          ]),
        ]),
        // Three tiles: the two people, each with a cat, and the ND mark.
        img(
          src: '/hero.webp',
          alt: '',
          width: 600,
          height: 600,
          // A screen with two pixels for each point gets the larger file.
          attributes: const {'srcset': '/hero.webp 1x, /hero-2x.webp 2x'},
          classes: 'hidden w-full lg:block',
        ),
      ],
    ),
  ]);
}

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
  Component build(
    BuildContext context,
  ) => section(id: 'services', classes: '$_wrap scroll-mt-16 py-20', [
    h2(classes: _sectionTitle, [_t(part.title)]),
    ul(classes: 'mt-10 grid gap-6 sm:grid-cols-2 lg:grid-cols-4', [
      for (final (index, service) in part.items.indexed)
        li([
          ShadCard(className: 'h-full', [
            ShadCardHeader([
              span(
                classes:
                    'mb-2 block h-2 w-12 rounded-full ${_tones[index % _tones.length]}',
                attributes: const {'aria-hidden': 'true'},
                [],
              ),
              h3(classes: 'text-xl leading-tight font-bold', [
                _t(service.title),
              ]),
            ]),
            ShadCardContent([
              div(classes: 'text-muted-foreground', [RawText(service.html)]),
            ]),
          ]),
        ]),
    ]),
  ]);
}

class _Work extends StatelessComponent {
  const _Work(this.part);

  final Section<Product> part;

  @override
  Component build(BuildContext context) => section(
    id: 'work',
    classes: 'scroll-mt-16 border-y bg-muted/50',
    [
      div(classes: '$_wrap py-20', [
        h2(classes: _sectionTitle, [_t(part.title)]),
        ul(classes: 'mt-10 grid gap-6 sm:grid-cols-2 lg:grid-cols-3', [
          for (final product in part.items)
            li([
              ShadCard(
                className: 'relative h-full transition-shadow hover:shadow-md',
                [
                  ShadCardHeader([
                    ShadBadge(variant: BadgeVariant.secondary, [
                      _t(product.kind),
                    ]),
                    h3(classes: 'mt-2 text-xl leading-tight font-bold', [
                      a(
                        href: product.url,
                        // The link covers the card, so the whole card is one target.
                        classes: 'after:absolute after:inset-0 hover:underline',
                        attributes: const {'rel': 'noopener'},
                        [_t(product.title)],
                      ),
                    ]),
                  ]),
                  ShadCardContent([
                    div(classes: 'text-muted-foreground', [
                      RawText(product.html),
                    ]),
                  ]),
                ],
              ),
            ]),
        ]),
      ]),
    ],
  );
}

class _Team extends StatelessComponent {
  const _Team(this.content, {required this.draft});

  final SiteContent content;

  Section<Person> get part => content.team;
  _Words get words => _Words.of(content.locale);

  /// True to show a note where a part of a person is missing. A release
  /// page leaves the missing part out.
  final bool draft;

  @override
  Component build(
    BuildContext context,
  ) => section(id: 'team', classes: '$_wrap scroll-mt-16 py-20', [
    h2(classes: _sectionTitle, [_t(part.title)]),
    // One large tile for each person. The portrait is the main element,
    // so a person with no role and no bio still fills the tile.
    ul(classes: 'mt-10 grid gap-8 sm:grid-cols-2', [
      for (final person in part.items)
        li(
          attributes: const {'data-test': 'person'},
          [
            ShadCard(className: 'group h-full gap-0! overflow-hidden py-0!', [
              ShadAvatar(
                className:
                    'aspect-square size-auto! w-full rounded-none! '
                    'bg-muted',
                [
                  if (person.photo case final photo?)
                    ShadAvatarImage(
                      src: photo,
                      alt: '${words.portraitOf} ${person.name}',
                      className:
                          'object-cover transition-transform duration-500 '
                          'group-hover:scale-105 '
                          'motion-reduce:transition-none '
                          'motion-reduce:group-hover:scale-100',
                    )
                  else
                    ShadAvatarFallback(
                      className: 'rounded-none! text-8xl! font-bold',
                      [
                        span(
                          attributes: const {'aria-hidden': 'true'},
                          [_t(person.initials)],
                        ),
                      ],
                    ),
                ],
              ),
              ShadCardContent(className: 'p-6! sm:p-8!', [
                h3(
                  classes:
                      'text-2xl leading-tight font-bold tracking-tight '
                      'sm:text-3xl',
                  [_t(person.name)],
                ),
                if (person.role ?? (draft ? words.roleToCome : null)
                    case final role?)
                  p(
                    classes: 'mt-2 text-base font-medium text-muted-foreground',
                    [_t(role)],
                  ),
                if (person.bioHtml.isNotEmpty)
                  div(classes: 'prose mt-4', [RawText(person.bioHtml)])
                else if (draft)
                  p(classes: 'mt-4', [_t(words.bioToCome)]),
                if (person.links.isNotEmpty)
                  p(classes: 'mt-5 flex gap-4 text-sm font-medium', [
                    for (final MapEntry(key: label, value: address)
                        in person.links.entries)
                      a(
                        href: address,
                        classes: 'underline underline-offset-4',
                        attributes: const {'rel': 'noopener'},
                        [_t(label)],
                      ),
                  ]),
              ]),
            ]),
          ],
        ),
    ]),
  ]);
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
    classes: 'scroll-mt-16 bg-primary text-primary-foreground',
    [
      div(classes: '$_wrap py-24 text-center', [
        h2(classes: 'text-4xl font-extrabold tracking-tight sm:text-5xl', [
          _t(contact.title),
        ]),
        if (contact.html.isNotEmpty)
          div(classes: 'mx-auto mt-4 max-w-xl text-lg opacity-80', [
            RawText(contact.html),
          ]),
        if (contact.address != null || draft)
          p(classes: 'mt-10', [
            if (contact.address case final address?)
              a(
                href: address,
                classes:
                    'inline-flex h-11 items-center justify-center rounded-md '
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

class _CommunityPart extends StatelessComponent {
  const _CommunityPart(this.community, this.words, {required this.draft});

  final Community community;
  final _Words words;

  /// True to show a note while the address is missing. A release page
  /// shows the image, the title, and the text only.
  final bool draft;

  @override
  Component build(BuildContext context) =>
      section(id: 'community', classes: 'scroll-mt-16 border-t', [
        div(classes: '$_wrap py-20', [
          // One black panel in both color modes. The image has a black
          // background, so it shows no edge inside the panel.
          div(
            classes:
                'grid items-center overflow-hidden rounded-2xl bg-black '
                'text-white lg:grid-cols-2',
            [
              img(
                src: '/${community.image}',
                alt: '',
                width: 1600,
                height: 900,
                loading: MediaLoading.lazy,
                classes: 'aspect-video w-full object-cover',
              ),
              div(classes: 'p-8 sm:p-12', [
                h2(classes: _sectionTitle, [_t(community.title)]),
                if (community.html.isNotEmpty)
                  div(classes: 'mt-4 text-lg text-white/70', [
                    RawText(community.html),
                  ]),
                if (community.address case final address?)
                  p(classes: 'mt-8', [
                    a(
                      href: address,
                      classes:
                          'inline-flex h-11 items-center justify-center '
                          'rounded-md bg-brand-mint px-7 text-base '
                          'font-medium text-ink transition-all '
                          'hover:bg-brand-mint/90',
                      attributes: const {
                        'data-slot': 'button',
                        'rel': 'noopener',
                      },
                      [_t(community.button)],
                    ),
                  ])
                else if (draft)
                  p(
                    classes: 'mt-8 text-sm text-white/70',
                    attributes: const {'data-test': 'community-missing'},
                    [_t(words.communityToCome)],
                  ),
              ]),
            ],
          ),
        ]),
      ]);
}

class _Foot extends StatelessComponent {
  const _Foot(this.links);

  /// Label to address, from `content/index.md`.
  final Map<String, String> links;

  @override
  Component build(BuildContext context) => footer([
    div(
      classes:
          '$_wrap flex h-20 items-center justify-between text-sm text-muted-foreground',
      [
        p([_t('NakamaDevs')]),
        if (links.isNotEmpty)
          p(classes: 'flex gap-6', [
            for (final MapEntry(key: label, value: address) in links.entries)
              a(
                href: address,
                classes: 'font-medium hover:text-foreground',
                attributes: const {'rel': 'noopener'},
                [_t(label)],
              ),
          ]),
      ],
    ),
  ]);
}
