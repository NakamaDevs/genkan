part of 'site.dart';

/// The words of the product pages, in one language.
class _ProductWords {
  const _ProductWords({
    required this.menu,
    required this.download,
    required this.demo,
    required this.tryDemo,
    required this.openDemo,
    required this.demoSoon,
    required this.docs,
    required this.readDocs,
    required this.changelog,
    required this.contributors,
    required this.privacy,
    required this.terms,
    required this.requires,
    required this.all,
    required this.platforms,
    required this.pictureToCome,
    required this.status,
  });

  final String menu;
  final String download;
  final String demo;
  final String tryDemo;
  final String openDemo;
  final String demoSoon;
  final String docs;
  final String readDocs;
  final String changelog;
  final String contributors;
  final String privacy;
  final String terms;
  final String requires;
  final String all;
  final String platforms;
  final String pictureToCome;
  final Map<PlatformStatus, String> status;

  static const english = _ProductWords(
    menu: 'Product',
    download: 'Download',
    demo: 'Demo',
    tryDemo: 'Try the demo',
    openDemo: 'Open the demo',
    demoSoon: 'The demo comes soon.',
    docs: 'Docs',
    readDocs: 'Read the docs',
    changelog: 'Changelog',
    contributors: 'For contributors',
    privacy: 'Privacy',
    terms: 'Terms',
    requires: 'Needs:',
    all: 'All',
    platforms: 'Platforms',
    pictureToCome: 'Picture to come:',
    status: {
      PlatformStatus.available: 'Available',
      PlatformStatus.beta: 'Beta',
      PlatformStatus.soon: 'Coming soon',
      PlatformStatus.planned: 'Planned',
    },
  );

  static const spanish = _ProductWords(
    menu: 'Producto',
    download: 'Descargar',
    demo: 'Demo',
    tryDemo: 'Prueba la demo',
    openDemo: 'Abrir la demo',
    demoSoon: 'La demo llega pronto.',
    docs: 'Docs',
    readDocs: 'Lee los docs',
    changelog: 'Cambios',
    contributors: 'Para colaboradores',
    privacy: 'Privacidad',
    terms: 'Términos',
    requires: 'Necesita:',
    all: 'Todo',
    platforms: 'Plataformas',
    pictureToCome: 'Imagen pendiente:',
    status: {
      PlatformStatus.available: 'Disponible',
      PlatformStatus.beta: 'Beta',
      PlatformStatus.soon: 'Próximamente',
      PlatformStatus.planned: 'Planeado',
    },
  );
}

/// Each page of the site of a product, by its path below the start of the
/// language. [demo] is true when the build has a demo for the product.
Map<String, Component> productPages(
  SiteContent content,
  ProductSite site, {
  required bool draft,
  required bool demo,
}) {
  final words = _Words.of(content.locale).product;
  Component shell(
    String path,
    String title,
    String? description,
    List<Component> children,
  ) => _Shell(
    content,
    title: '$title | ${path == site.path ? 'NakamaDevs' : site.product.title}',
    description: description,
    draft: draft,
    path: path,
    product: site,
    children: children,
  );
  Component text(ContentPage page, [List<Component> after = const []]) => shell(
    page.path,
    page.title,
    page.description,
    [_Article(title: page.title, html: page.html, after: after)],
  );
  Component changelog(String? platform) => shell(
    platform == null ? site.changelog.path : '${site.changelog.path}/$platform',
    [
      if (platform != null) site.releasePlatforms[platform]!,
      site.changelog.title,
    ].join(': '),
    site.changelog.description,
    [_Changelog(content, site, platform)],
  );

  return {
    site.path: shell(site.path, site.home.title, site.home.description, [
      _ProductHero(content, site, demo: demo),
      _Statement(site.statement),
      _Features(site, words, draft: draft),
    ]),
    site.download.path: text(site.download, [_Platforms(site, words)]),
    site.demo.path: text(site.demo, [
      if (demo)
        p(classes: 'mt-8', [
          LinkButton(
            words.openDemo,
            href: '/${site.demo.path}/app/',
            large: true,
          ),
        ])
      else
        p(
          classes: 'mt-8 rounded-lg border bg-muted px-4 py-3 font-medium',
          attributes: const {'data-test': 'demo-soon', 'role': 'note'},
          [_t(words.demoSoon)],
        ),
      div(classes: 'mt-14', [_Devices(site)]),
      p(classes: 'mt-8 text-sm text-muted-foreground', [_t(site.caption)]),
    ]),
    site.docs.path: text(site.docs, [_GuideIndex(content, site)]),
    for (final guide in site.guides)
      '${site.docs.path}/${guide.slug}': shell(
        '${site.docs.path}/${guide.slug}',
        guide.title,
        guide.description,
        [_GuideText(content, site, guide)],
      ),
    site.changelog.path: changelog(null),
    for (final platform in site.releasePlatforms.keys)
      '${site.changelog.path}/$platform': changelog(platform),
    site.privacy.path: text(site.privacy),
    site.terms.path: text(site.terms),
  };
}

/// The menu of a product, below the top bar. On a phone it scrolls to the
/// side.
class _ProductBar extends StatelessComponent {
  const _ProductBar(this.content, this.site, this.path);

  final SiteContent content;
  final ProductSite site;
  final String? path;

  static const _link =
      'text-muted-foreground transition-colors hover:text-foreground '
      'aria-[current]:text-foreground';

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale).product;
    return nav(
      classes: 'overflow-x-auto border-b',
      attributes: {'aria-label': words.menu, 'data-test': 'product-menu'},
      [
        div(
          classes:
              '$_wrap flex h-14 min-w-max items-center gap-5 text-sm '
              'font-medium whitespace-nowrap sm:gap-8',
          [
            a(
              href: '${content.base}/${site.path}/',
              classes: 'mr-auto flex items-center gap-2 text-base font-bold',
              // Each page of the product is below this one, so only the
              // page itself has the mark.
              attributes: {if (path == site.path) 'aria-current': 'page'},
              [
                img(src: '/${site.product.icon}', alt: '', classes: 'size-7'),
                _t(site.product.title),
              ],
            ),
            for (final (label, page) in [
              (words.download, site.download),
              (words.demo, site.demo),
              (words.docs, site.docs),
              (words.changelog, site.changelog),
            ])
              a(
                href: '${content.base}/${page.path}/',
                classes: _link,
                attributes: _current(path, page.path),
                [_t(label)],
              ),
            a(
              href: site.product.url,
              classes: _link,
              attributes: const {'rel': 'noopener'},
              [_t('GitHub')],
            ),
          ],
        ),
      ],
    );
  }
}

/// The end of each product page: a last call to action, and the links that
/// each page must have.
class _ProductClosing extends StatelessComponent {
  const _ProductClosing(this.content, this.site);

  final SiteContent content;
  final ProductSite site;

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale).product;
    final base = content.base;
    return section(classes: 'border-t bg-muted/50', [
      div(classes: '$_wrap py-28 text-center sm:py-40', [
        h2(classes: _sectionTitle, [_t(site.closing)]),
        p(classes: 'mt-8 flex flex-wrap justify-center gap-3', [
          LinkButton(
            words.download,
            href: '$base/${site.download.path}/',
            large: true,
          ),
          LinkButton(
            words.readDocs,
            href: '$base/${site.docs.path}/',
            outline: true,
            large: true,
          ),
        ]),
        p(
          classes:
              'mt-10 flex flex-wrap justify-center gap-x-6 gap-y-2 text-sm '
              'font-medium text-muted-foreground',
          [
            for (final (label, address) in [
              ('GitHub', site.product.url),
              (words.contributors, site.contributors),
              (
                '${site.product.title}: ${words.privacy}',
                '$base/${site.privacy.path}/',
              ),
              (
                '${site.product.title}: ${words.terms}',
                '$base/${site.terms.path}/',
              ),
            ])
              a(
                href: address,
                classes: 'hover:text-foreground',
                attributes: {
                  if (address.startsWith('https://')) 'rel': 'noopener',
                },
                [_t(label)],
              ),
          ],
        ),
      ]),
    ]);
  }
}

class _ProductHero extends StatelessComponent {
  const _ProductHero(this.content, this.site, {required this.demo});

  final SiteContent content;
  final ProductSite site;
  final bool demo;

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale).product;
    return _Stage(classes: 'pt-20 pb-10 sm:pt-32', [
      div(classes: '$_wrap rise text-center', [
        h1(
          classes:
              'mx-auto max-w-5xl text-6xl leading-[.98] font-extrabold '
              'tracking-[-0.035em] [word-spacing:0.06em] text-balance sm:text-8xl',
          [_t(site.headline)],
        ),
        div(classes: 'mx-auto mt-8 max-w-2xl text-lg sm:text-xl', [
          RawText(site.home.html),
        ]),
        p(classes: 'mt-10 flex flex-wrap justify-center gap-3', [
          LinkButton(
            words.download,
            href: '${content.base}/${site.download.path}/',
            large: true,
          ),
          LinkButton(
            demo ? words.tryDemo : words.readDocs,
            href: '${content.base}/${demo ? site.demo.path : site.docs.path}/',
            outline: true,
            large: true,
          ),
        ]),
      ]),
      div(classes: 'rise rise-late mx-auto mt-16 max-w-6xl px-6 sm:mt-24', [
        _Devices(site),
        // The hills change their colors with the size of the page, so the
        // text has its own ground.
        p(
          classes:
              'mx-auto mt-10 w-fit rounded-2xl bg-background/85 px-5 py-2 '
              'text-center text-sm font-medium',
          [_t(site.caption)],
        ),
      ]),
    ]);
  }
}

/// The features: each one has the full width of the page, half text and half
/// picture or code. The picture changes its side from one to the next.
class _Features extends StatelessComponent {
  const _Features(this.site, this.words, {required this.draft});

  final ProductSite site;
  final _ProductWords words;

  /// True to show a note where a picture is missing.
  final bool draft;

  @override
  Component build(BuildContext context) => Component.fragment([
    for (final (index, feature) in site.features.indexed)
      section(classes: 'grid lg:min-h-[44rem] lg:grid-cols-2', [
        div(
          classes:
              'flex items-center px-6 py-20 sm:px-12 lg:px-16 lg:py-28 '
              'xl:px-24',
          [
            div(classes: 'max-w-xl', [
              h2(classes: _sectionTitle, [_t(feature.title)]),
              div(classes: 'prose mt-6 text-xl text-muted-foreground', [
                RawText(feature.html),
              ]),
              if (feature.wanted case final wanted? when draft)
                p(
                  classes:
                      'mt-6 rounded-lg border border-dashed px-4 py-3 text-sm',
                  attributes: const {'data-test': 'picture-missing'},
                  [_t('${words.pictureToCome} $wanted')],
                ),
            ]),
          ],
        ),
        _media(feature, left: index.isOdd),
      ]),
  ]);

  Component _media(Feature feature, {required bool left}) {
    final side = left ? 'lg:order-first' : '';
    if (feature.picture case final picture?) {
      // On a wide page the window goes past the right edge of its half, so
      // its text is large enough to read and its left side stays in view.
      return _Stage(
        classes: 'flex items-center px-6 py-16 sm:p-14 lg:pr-0 $side',
        [
          div(classes: 'w-full shrink-0 lg:w-[56rem]', [
            _Window(_Screen(picture)),
          ]),
        ],
      );
    }
    return div(
      classes: 'night flex min-w-0 items-center px-6 py-20 sm:p-14 $side',
      [
        _Window(
          night: true,
          pre(
            classes:
                'overflow-x-auto px-5 pt-3 pb-8 font-mono text-sm leading-8 '
                'sm:px-7 sm:text-base',
            [
              code([_t(feature.code ?? '')]),
            ],
          ),
        ),
      ],
    );
  }
}

class _Platforms extends StatelessComponent {
  const _Platforms(this.site, this.words);

  final ProductSite site;
  final _ProductWords words;

  @override
  Component build(BuildContext context) =>
      ul(classes: 'mt-12 divide-y border-y', [
        for (final platform in site.platforms)
          li(id: platform.slug, classes: 'scroll-mt-20 py-8', [
            div(classes: 'flex flex-wrap items-center gap-3', [
              h2(classes: 'text-2xl font-bold tracking-tight', [
                _t(platform.title),
              ]),
              ShadBadge(
                variant: platform.status == PlatformStatus.available
                    ? BadgeVariant.defaultVariant
                    : BadgeVariant.secondary,
                [_t(words.status[platform.status]!)],
              ),
            ]),
            if (platform.requirement case final requirement?)
              p(classes: 'mt-2 text-sm text-muted-foreground', [
                _t('${words.requires} $requirement'),
              ]),
            if (platform.html.isNotEmpty)
              div(classes: 'prose mt-4', [RawText(platform.html)]),
            if (platform.links.isNotEmpty)
              p(classes: 'mt-4 flex flex-wrap gap-6 text-sm font-medium', [
                for (final MapEntry(key: label, value: address)
                    in platform.links.entries)
                  a(
                    href: address,
                    classes: 'underline underline-offset-4',
                    attributes: const {'rel': 'noopener'},
                    [_t(label)],
                  ),
              ]),
          ]),
      ]);
}

/// The guide pages by group, in the order of the files.
Map<String, List<Guide>> _groups(ProductSite site) {
  final groups = <String, List<Guide>>{};
  for (final guide in site.guides) {
    (groups[guide.group] ??= []).add(guide);
  }
  return groups;
}

class _GuideIndex extends StatelessComponent {
  const _GuideIndex(this.content, this.site);

  final SiteContent content;
  final ProductSite site;

  @override
  Component build(BuildContext context) =>
      div(classes: 'mt-12 grid gap-10 sm:grid-cols-2', [
        for (final MapEntry(key: group, value: guides) in _groups(site).entries)
          section([
            h2(classes: 'text-xl font-bold', [_t(group)]),
            ul(classes: 'mt-4 grid gap-4', [
              for (final guide in guides)
                li([
                  a(
                    href: '${content.base}/${site.docs.path}/${guide.slug}/',
                    classes: 'font-medium underline underline-offset-4',
                    [_t(guide.title)],
                  ),
                  p(classes: 'mt-1 text-sm text-muted-foreground', [
                    _t(guide.description),
                  ]),
                ]),
            ]),
          ]),
      ]);
}

/// One guide page, with the groups at the side. On a phone the groups are
/// below the text.
class _GuideText extends StatelessComponent {
  const _GuideText(this.content, this.site, this.guide);

  final SiteContent content;
  final ProductSite site;
  final Guide guide;

  @override
  Component build(
    BuildContext context,
  ) => div(classes: '$_wrap grid lg:grid-cols-[14rem_1fr]', [
    nav(
      classes: 'order-last pb-20 text-sm lg:order-first lg:py-20',
      attributes: {'aria-label': _Words.of(content.locale).product.docs},
      [
        for (final MapEntry(key: group, value: guides) in _groups(site).entries)
          div(classes: 'mb-6', [
            p(classes: 'font-bold', [_t(group)]),
            ul(classes: 'mt-2 grid gap-2', [
              for (final other in guides)
                li([
                  a(
                    href: '${content.base}/${site.docs.path}/${other.slug}/',
                    classes: other.slug == guide.slug
                        ? 'font-medium'
                        : 'text-muted-foreground hover:text-foreground',
                    attributes: {
                      if (other.slug == guide.slug) 'aria-current': 'page',
                    },
                    [_t(other.title)],
                  ),
                ]),
            ]),
          ]),
      ],
    ),
    // A long line of code must scroll, not make the column wider.
    // The article has its own space at the sides, so take that of the column.
    div(classes: '-mx-6 min-w-0', [
      _Article(title: guide.title, html: guide.html),
    ]),
  ]);
}

/// The releases, all of them or those of one [platform]. The filter is a
/// row of links, because each platform has its own page.
class _Changelog extends StatelessComponent {
  const _Changelog(this.content, this.site, this.platform);

  final SiteContent content;
  final ProductSite site;
  final String? platform;

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale);
    final address = '${content.base}/${site.changelog.path}/';
    Component filter(String label, String href, {required bool selected}) => a(
      href: href,
      classes:
          'rounded-md border px-3 py-1 text-sm font-medium '
          '${selected ? 'bg-primary text-primary-foreground' : 'hover:bg-accent'}',
      attributes: {if (selected) 'aria-current': 'page'},
      [_t(label)],
    );
    return _Article(
      title: site.changelog.title,
      html: site.changelog.html,
      after: [
        nav(
          classes: 'mt-10 flex flex-wrap gap-2',
          attributes: {'aria-label': words.product.platforms},
          [
            filter(words.product.all, address, selected: platform == null),
            for (final MapEntry(key: slug, value: title)
                in site.releasePlatforms.entries)
              filter(title, '$address$slug/', selected: platform == slug),
          ],
        ),
        div(classes: 'mt-10 divide-y border-y', [
          for (final release in site.releases)
            if (platform == null || platform == release.platform)
              section(
                id: '${release.platform}-${release.version}',
                classes: 'scroll-mt-20 py-8',
                [
                  _Day(release.date, words),
                  h2(classes: 'mt-1 text-2xl font-bold tracking-tight', [
                    _t('${release.title} ${release.version}'),
                  ]),
                  div(classes: 'prose mt-4', [RawText(release.html)]),
                ],
              ),
        ]),
      ],
    );
  }
}
