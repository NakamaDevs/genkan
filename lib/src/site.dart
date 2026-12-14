import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:shadcn_jaspr/shadcn_jaspr.dart';

import 'content.dart';

Component _t(String value) => Component.text(value);

const _wrap = 'mx-auto w-full max-w-6xl px-6';
const _sectionTitle = 'text-3xl font-extrabold tracking-tight sm:text-4xl';

/// One HTML document of the site: the head, the menu, [children], and the
/// footer. No page needs JavaScript.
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
    this.index = true,
  });

  final SiteContent content;
  final String title;
  final String? description;
  final bool draft;

  /// False for a page that search engines must not list.
  final bool index;
  final List<Component> children;

  @override
  Component build(BuildContext context) => Document(
    title: title,
    lang: 'en',
    meta: {
      'description': ?description,
      'color-scheme': 'light dark',
      if (draft)
        'robots': 'noindex, nofollow'
      else if (!index)
        'robots': 'noindex',
    },
    head: [
      link(rel: 'stylesheet', href: '/styles.css'),
      link(rel: 'icon', type: 'image/svg+xml', href: '/favicon.svg'),
    ],
    body: div(classes: 'flex min-h-screen flex-col', [
      if (draft) const _DraftBanner(),
      _TopBar(content),
      main_(classes: 'flex-1', children),
      const _Foot(),
    ]),
  );
}

/// The home page: the hero and the four parts.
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
    children: [
      _Hero(content.home),
      _Services(content.services),
      _Work(content.work),
      _Team(content.team, draft: draft),
      _ContactPart(content.contact, draft: draft),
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
          const LinkButton('Go to the home page', href: '/'),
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
  const _DraftBanner();

  @override
  Component build(BuildContext context) => p(
    classes:
        'bg-brand-yellow px-6 py-2 text-center text-sm font-medium text-ink',
    attributes: const {'data-test': 'draft', 'role': 'note'},
    [_t('Draft. Some texts and photos are placeholders. Not for publication.')],
  );
}

class _TopBar extends StatelessComponent {
  const _TopBar(this.content);

  final SiteContent content;

  static const _navLink =
      'hidden text-sm font-medium text-muted-foreground transition-colors '
      'hover:text-foreground sm:inline';

  @override
  Component build(BuildContext context) => header(
    classes: 'sticky top-0 z-10 border-b bg-background/85 backdrop-blur',
    [
      div(classes: '$_wrap flex h-16 items-center justify-between', [
        a(
          href: '/',
          classes:
              'flex items-center gap-2 text-lg font-extrabold tracking-tight',
          attributes: const {'aria-label': 'NakamaDevs, home'},
          [
            span(
              classes:
                  'flex size-8 items-center justify-center rounded-md '
                  'bg-primary text-base text-primary-foreground',
              attributes: const {'aria-hidden': 'true', 'lang': 'ja'},
              [_t('仲')],
            ),
            span([_t('NakamaDevs')]),
          ],
        ),
        // The parts of the home page, then each page that has a `nav`
        // label, then the contact button.
        nav(
          classes: 'flex items-center gap-6',
          attributes: const {'aria-label': 'Main'},
          [
            a(href: '/#services', classes: _navLink, [
              _t(content.services.nav),
            ]),
            a(href: '/#work', classes: _navLink, [_t(content.work.nav)]),
            a(href: '/#team', classes: _navLink, [_t(content.team.nav)]),
            for (final page in content.pages)
              if (page.nav case final label?)
                a(href: '/${page.path}/', classes: _navLink, [_t(label)]),
            LinkButton(content.contact.nav, href: '/#contact'),
          ],
        ),
      ]),
    ],
  );
}

class _Hero extends StatelessComponent {
  const _Hero(this.home);

  final Home home;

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
              _t('nakama: companions'),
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
            const LinkButton('See our work', href: '/#work', large: true),
            const LinkButton(
              'Meet the team',
              href: '#team',
              outline: true,
              large: true,
            ),
          ]),
        ]),
        // Three plain blocks, as a picture of parts that fit together.
        div(
          classes: 'hidden grid-cols-2 gap-4 lg:grid',
          attributes: const {'aria-hidden': 'true'},
          [
            div(classes: 'row-span-2 rounded-xl bg-brand-coral', []),
            div(classes: 'aspect-square rounded-xl bg-brand-yellow', []),
            div(classes: 'aspect-square rounded-full bg-brand-mint', []),
          ],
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
  const _Team(this.part, {required this.draft});

  final Section<Person> part;

  /// True to show a note where a part of a person is missing. A release
  /// page leaves the missing part out.
  final bool draft;

  @override
  Component build(BuildContext context) =>
      section(id: 'team', classes: '$_wrap scroll-mt-16 py-20', [
        h2(classes: _sectionTitle, [_t(part.title)]),
        ul(classes: 'mt-10 grid gap-6 md:grid-cols-2', [
          for (final person in part.items)
            li(
              attributes: const {'data-test': 'person'},
              [
                ShadCard(className: 'h-full', [
                  ShadCardContent(className: 'flex items-start gap-5', [
                    ShadAvatar(className: 'size-20!', [
                      if (person.photo case final photo?)
                        ShadAvatarImage(
                          src: photo,
                          alt: 'Portrait of ${person.name}',
                          className: 'object-cover',
                        )
                      else
                        ShadAvatarFallback(className: 'text-2xl! font-bold', [
                          span(
                            attributes: const {'aria-hidden': 'true'},
                            [_t(person.initials)],
                          ),
                        ]),
                    ]),
                    div([
                      h3(classes: 'text-xl leading-tight font-bold', [
                        _t(person.name),
                      ]),
                      if (person.role ?? (draft ? 'Role to come' : null)
                          case final role?)
                        p(
                          classes:
                              'mt-1 text-sm font-medium text-muted-foreground',
                          [_t(role)],
                        ),
                      if (person.bioHtml.isNotEmpty)
                        div(classes: 'prose mt-3', [RawText(person.bioHtml)])
                      else if (draft)
                        p(classes: 'mt-3', [_t('A short bio comes here.')]),
                      if (person.links.isNotEmpty)
                        p(classes: 'mt-3 flex gap-4 text-sm font-medium', [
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
                ]),
              ],
            ),
        ]),
      ]);
}

class _ContactPart extends StatelessComponent {
  const _ContactPart(this.contact, {required this.draft});

  final Contact contact;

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
                    [_t('Contact address to come')],
                  ),
                ],
              ),
          ]),
      ]),
    ],
  );
}

class _Foot extends StatelessComponent {
  const _Foot();

  @override
  Component build(BuildContext context) => footer([
    div(
      classes:
          '$_wrap flex h-20 items-center justify-between text-sm text-muted-foreground',
      [
        p([_t('NakamaDevs')]),
        a(
          href: 'https://github.com/NakamaDevs',
          classes: 'font-medium hover:text-foreground',
          attributes: const {'rel': 'noopener'},
          [_t('GitHub')],
        ),
      ],
    ),
  ]);
}
