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
    required this.live,
    required this.onComputer,
    required this.onPhone,
    required this.skipDemo,
    required this.docs,
    required this.readDocs,
    required this.changelog,
    required this.contributors,
    required this.privacy,
    required this.terms,
    required this.requires,
    required this.noVersion,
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

  /// The start of the title of each live frame.
  final String live;
  final String onComputer;
  final String onPhone;
  final String skipDemo;
  final String docs;
  final String readDocs;
  final String changelog;
  final String contributors;
  final String privacy;
  final String terms;
  final String requires;
  final String noVersion;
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
    live: 'Live demo',
    onComputer: 'on a computer',
    onPhone: 'on a phone',
    skipDemo: 'Skip this demo',
    docs: 'Docs',
    readDocs: 'Read the docs',
    changelog: 'Changelog',
    contributors: 'For contributors',
    privacy: 'Privacy',
    terms: 'Terms',
    requires: 'Needs:',
    noVersion: 'No version yet',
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
    live: 'Demo en vivo, en inglés',
    onComputer: 'en un ordenador',
    onPhone: 'en un teléfono',
    skipDemo: 'Saltar esta demo',
    docs: 'Docs',
    readDocs: 'Lee los docs',
    changelog: 'Cambios',
    contributors: 'Para colaboradores',
    privacy: 'Privacidad',
    terms: 'Términos',
    requires: 'Necesita:',
    noVersion: 'Todavía sin versión',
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
/// language. [demo] is true when the build has a demo for the product. The
/// demo then has the address of the demo page of the first language, so that
/// page is not in the result.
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
      div(classes: '$_mosaic mt-1.5', [
        _Statement(site.statement, mark: site.mark),
      ]),
      _Features(
        site,
        words,
        page: '${content.base}/${site.path}/',
        draft: draft,
        demo: demo,
      ),
    ]),
    site.download.path: shell(
      site.download.path,
      site.download.title,
      site.download.description,
      [_Download(site, words)],
    ),
    if (!demo || content.base.isNotEmpty)
      site.demo.path: text(site.demo, [
        if (demo)
          p(classes: 'mt-8', [
            LinkButton(
              words.openDemo,
              href: '/${site.demo.path}/',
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
    site.docs.path: shell(
      site.docs.path,
      site.docs.title,
      site.docs.description,
      [_GuidePage(content, site)],
    ),
    for (final guide in site.guides)
      '${site.docs.path}/${guide.slug}': shell(
        '${site.docs.path}/${guide.slug}',
        guide.title,
        guide.description,
        [_GuidePage(content, site, guide)],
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
      classes: 'overflow-x-auto',
      attributes: {'aria-label': words.menu, 'data-test': 'product-menu'},
      [
        div(
          classes:
              'flex h-14 min-w-max px-6 sm:px-10 items-center gap-5 text-sm '
              'font-medium whitespace-nowrap sm:gap-8',
          [
            a(
              href: '${content.base}/${site.path}/',
              classes: 'mr-auto flex items-center gap-2 text-base font-medium',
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

/// The end of each product page: the links that each page must have, and a
/// last call to action. The download page and the guide have the links only,
/// because their reader is already there.
class _ProductClosing extends StatelessComponent {
  const _ProductClosing(this.content, this.site, this.path);

  final SiteContent content;
  final ProductSite site;
  final String? path;

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale).product;
    final base = content.base;
    final links = [
      for (final (label, address) in [
        ('GitHub', site.product.url),
        (words.contributors, site.contributors),
        (
          '${site.product.title}: ${words.privacy}',
          '$base/${site.privacy.path}/',
        ),
        ('${site.product.title}: ${words.terms}', '$base/${site.terms.path}/'),
      ])
        a(
          href: address,
          classes: 'hover:text-foreground',
          attributes: {if (address.startsWith('https://')) 'rel': 'noopener'},
          [_t(label)],
        ),
    ];
    if (path == site.download.path ||
        path == site.docs.path ||
        (path?.startsWith('${site.docs.path}/') ?? false)) {
      return p(
        classes:
            'flex flex-wrap gap-x-6 gap-y-2 px-6 pt-10 text-sm font-medium '
            'text-muted-foreground sm:justify-end sm:px-10',
        links,
      );
    }
    return section(classes: _mosaic, [
      div(classes: '$_panel bg-muted px-6 py-20 text-center sm:py-28', [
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
          links,
        ),
      ]),
    ]);
  }
}

/// The first screen of a product: the words, the UI on a computer, and the
/// UI on a phone, each in its own column.
class _ProductHero extends StatelessComponent {
  const _ProductHero(this.content, this.site, {required this.demo});

  final SiteContent content;
  final ProductSite site;
  final bool demo;

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale).product;
    return div(
      classes:
          '$_mosaic lg:min-h-[min(calc(100svh-8rem),52rem)] '
          'lg:grid-cols-[5fr_7fr_5fr] xl:grid-cols-[5fr_8fr_4fr]',
      [
        div(classes: 'rise flex flex-col justify-end p-6 sm:p-8', [
          img(src: '/${site.product.icon}', alt: '', classes: 'size-16'),
          h1(
            classes:
                'mt-6 text-3xl leading-[1.08] font-medium '
                'tracking-[-0.03em] sm:text-4xl',
            [_TwoTone(site.headline, lines: true)],
          ),
          div(classes: 'mt-4 text-lg leading-snug text-muted-foreground', [
            RawText(site.home.html),
          ]),
          p(classes: 'mt-6 flex flex-wrap gap-2', [
            LinkButton(
              words.download,
              href: '${content.base}/${site.download.path}/',
            ),
            LinkButton(
              demo ? words.tryDemo : words.readDocs,
              href:
                  '${content.base}/${demo ? site.demo.path : site.docs.path}/',
              outline: true,
            ),
          ]),
          p(classes: 'mt-6 text-sm text-muted-foreground', [_t(site.caption)]),
        ]),
        // The window fits its panel, so each part of the demo is in reach.
        _Stage(
          classes:
              'rise rise-late flex items-center rounded-xl px-4 py-12 sm:px-8 '
              'lg:px-4 xl:px-6',
          [
            _Window(
              _Live(
                _Screen(
                  site.picture,
                  ratio: _tall,
                  position: 'object-left-top',
                ),
                address: demo ? '/${site.demo.path}/' : null,
                title:
                    '${words.live}: ${site.product.title} ${words.onComputer}',
                page: '${content.base}/${site.path}/',
                skip: words.skipDemo,
                width: _desktop,
              ),
            ),
          ],
        ),
        _Stage(
          classes:
              'rise rise-late flex items-center justify-center rounded-xl '
              'px-4 py-12',
          [
            div(classes: 'w-full max-w-80', [
              _Phone(
                site.phone,
                live: (still) => _Live(
                  still,
                  address: demo ? '/${site.demo.path}/' : null,
                  title:
                      '${words.live}: ${site.product.title} ${words.onPhone}',
                  page: '${content.base}/${site.path}/',
                  skip: words.skipDemo,
                  width: 390,
                ),
              ),
            ]),
          ],
        ),
      ],
    );
  }
}

/// The smallest width with the tabs of the Atode web app.
const _desktop = 800;

/// A window that is tall enough to use the app in it.
const _tall = 'aspect-[4/5] sm:aspect-square';

/// The features, as panels in rows of six columns. The first one has a full
/// row, a feature with code has two columns, and another picture has three.
class _Features extends StatelessComponent {
  const _Features(
    this.site,
    this.words, {
    required this.page,
    required this.draft,
    required this.demo,
  });

  final ProductSite site;
  final _ProductWords words;

  /// The address of this page.
  final String page;

  /// True to show a note where a picture is missing.
  final bool draft;

  /// True when the build has a demo for the product.
  final bool demo;

  @override
  Component build(BuildContext context) =>
      div(classes: '$_mosaic my-1.5 lg:grid-cols-6', [
        for (final (index, feature) in site.features.indexed)
          if (index == 0)
            _wide(feature)
          else if (feature.picture case final picture?)
            _panelOf(
              feature,
              columns: 3,
              media: div(classes: 'px-4 pt-10 sm:px-10 sm:pt-14', [
                _windowOf(feature, picture, _wideWindow),
              ]),
            )
          else
            _panelOf(
              feature,
              columns: 2,
              media: div(classes: 'flex items-end px-6 pt-10 lg:h-48', [
                _codeOf(feature),
              ]),
            ),
      ]);

  /// The picture in one panel, and the words in the next one.
  Component _wide(Feature feature) => section(
    classes: 'grid gap-1.5 lg:col-span-6 lg:min-h-[44rem] lg:grid-cols-2',
    attributes: const {'data-columns': '6'},
    [
      _Stage(classes: 'flex items-center rounded-xl px-4 py-12 sm:px-10', [
        if (feature.picture case final picture?)
          _windowOf(feature, picture, _tall)
        else
          _codeOf(feature),
      ]),
      div(classes: '$_panel flex items-center bg-muted p-6 py-16 sm:p-10', [
        div(classes: 'max-w-lg', _words(feature)),
      ]),
    ],
  );

  static const _wideWindow = 'aspect-[4/5] sm:aspect-[6/5]';

  Component _windowOf(Feature feature, Picture picture, String ratio) =>
      _Window(
        _Live(
          _Screen(picture, ratio: ratio, position: 'object-left-top'),
          address: switch (feature.demo) {
            final view? when demo => '/${site.demo.path}/$view',
            _ => null,
          },
          title: '${words.live}: ${feature.title}',
          page: page,
          skip: words.skipDemo,
          width: _desktop,
        ),
      );

  Component _panelOf(
    Feature feature, {
    required int columns,
    required Component media,
  }) => section(
    classes:
        '$_panel flex min-w-0 flex-col bg-muted '
        '${columns == 3 ? 'lg:col-span-3' : 'lg:col-span-2'}',
    attributes: {'data-columns': '$columns'},
    [media, div(classes: 'p-6 pt-10 sm:p-10', _words(feature))],
  );

  Component _codeOf(Feature feature) => _Window(
    night: true,
    pre(
      classes:
          'overflow-x-auto px-5 pt-2 pb-6 font-mono text-[.8125rem] leading-7',
      [
        code([_t(feature.code ?? '')]),
      ],
    ),
  );

  List<Component> _words(Feature feature) => [
    h2(classes: 'text-lg leading-snug font-medium sm:text-[1.3rem]', [
      _t(feature.title),
    ]),
    div(classes: 'prose $_sideText', [RawText(feature.html)]),
    if (feature.wanted case final wanted? when draft)
      p(
        classes: 'mt-6 rounded-lg border border-dashed px-4 py-3 text-sm',
        attributes: const {'data-test': 'picture-missing'},
        [_t('${words.pictureToCome} $wanted')],
      ),
  ];
}

/// The items by [group], in the order of the list.
Map<String, List<T>> _byGroup<T>(List<T> items, String Function(T) group) {
  final groups = <String, List<T>>{};
  for (final item in items) {
    (groups[group(item)] ??= []).add(item);
  }
  return groups;
}

/// Our own drawing for each kind of platform, in the color of the text.
const _drawings = {
  PlatformIcon.puzzle:
      '<path d="M5 10h7a4 4 0 1 1 8 0h7v7a4 4 0 1 0 0 8v3H5z"/>',
  PlatformIcon.browser: '<rect x="3" y="6" width="26" height="20" rx="3"/><path d="M3 12h26M7 9h.01M10 9h.01"/>',
  PlatformIcon.laptop:
      '<rect x="6" y="7" width="20" height="14" rx="2"/><path d="M2 25h28"/>',
  PlatformIcon.desktop: '<rect x="3" y="5" width="26" height="17" rx="2"/><path d="M16 22v5M10 27h12"/>',
  PlatformIcon.phone:
      '<rect x="9" y="3" width="14" height="26" rx="3"/><path d="M14 25h4"/>',
  PlatformIcon.terminal: '<rect x="3" y="5" width="26" height="22" rx="3"/><path d="m9 12 4 4-4 4M16 20h6"/>',
  PlatformIcon.keyboard: '<rect x="2" y="8" width="28" height="16" rx="3"/><path d="M7 13h.01M12 13h.01M17 13h.01M22 13h.01M10 19h12"/>',
  PlatformIcon.server: '<rect x="4" y="5" width="24" height="9" rx="2"/><rect x="4" y="18" width="24" height="9" rx="2"/><path d="M9 9.5h.01M9 22.5h.01M15 9.5h8M15 22.5h8"/>',
};

/// The download page: one wide panel with the title, then a row for each
/// group of platforms. The columns of all the parts are the same.
class _Download extends StatelessComponent {
  const _Download(this.site, this.words);

  final ProductSite site;
  final _ProductWords words;

  static const _row = 'grid gap-1.5 lg:grid-cols-4';

  @override
  Component build(BuildContext context) => div(classes: _mosaic, [
    div(classes: '$_panel grid bg-muted lg:grid-cols-4', [
      div(
        classes:
            'px-6 py-14 sm:px-10 lg:col-span-3 lg:col-start-2 lg:pt-32 '
            'lg:pb-16',
        [
          h1(classes: _pageTitle, [_t(site.download.title)]),
          div(classes: 'prose mt-5 max-w-2xl $_sideText', [
            RawText(site.download.html),
          ]),
        ],
      ),
    ]),
    for (final MapEntry(key: group, value: platforms) in _byGroup(
      site.platforms,
      (platform) => platform.group,
    ).entries)
      section(
        classes: _row,
        attributes: const {'data-test': 'platforms'},
        [
          h2(
            classes:
                'px-4 pt-6 pb-1 text-lg text-muted-foreground lg:rounded-xl '
                'lg:bg-muted lg:p-10 lg:text-[1.3rem]',
            [_t(group)],
          ),
          ul(
            classes:
                'grid gap-1.5 lg:col-span-3 '
                '${platforms.length == 3 ? 'md:grid-cols-3' : 'sm:grid-cols-2'}',
            attributes: {'data-columns': '${platforms.length}'},
            [for (final platform in platforms) _panelOf(platform)],
          ),
        ],
      ),
  ]);

  Component _panelOf(ProductPlatform platform) {
    final exists = switch (platform.status) {
      PlatformStatus.available || PlatformStatus.beta => true,
      PlatformStatus.soon || PlatformStatus.planned => false,
    };
    return li(
      id: platform.slug,
      classes: '$_panel flex scroll-mt-20 flex-col bg-muted p-6 lg:p-8 xl:p-10',
      [
        RawText(
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" class="size-9${exists ? '' : ' opacity-40'}" aria-hidden="true">${_drawings[platform.icon]}</svg>',
        ),
        div(classes: 'mt-6 flex flex-wrap items-center gap-x-3 gap-y-1.5', [
          h3(classes: 'text-lg leading-snug font-medium sm:text-[1.3rem]', [
            _t(platform.title),
          ]),
          ShadBadge(
            variant: switch (platform.status) {
              PlatformStatus.available => BadgeVariant.defaultVariant,
              PlatformStatus.beta => BadgeVariant.secondary,
              _ => BadgeVariant.outline,
            },
            // The panel is gray, so the quiet badges need a stronger edge.
            className: switch (platform.status) {
              PlatformStatus.available => '',
              PlatformStatus.beta => 'bg-foreground/12!',
              _ => 'border-foreground/35!',
            },
            [_t(words.status[platform.status]!)],
          ),
        ]),
        p(classes: 'mt-1.5 text-lg leading-snug text-muted-foreground', [
          _t(switch (platform.requirement) {
            final requirement? => '${words.requires} $requirement',
            null => words.noVersion,
          }),
        ]),
        if (platform.html.isNotEmpty)
          div(
            classes: 'prose mt-4 text-sm text-muted-foreground [&_code]:bg-background',
            [RawText(platform.html)],
          ),
        if (platform.links.isNotEmpty)
          p(classes: 'mt-auto flex flex-wrap gap-x-6 gap-y-2 pt-8', [
            for (final MapEntry(key: label, value: address)
                in platform.links.entries)
              a(
                href: address,
                classes: 'font-medium hover:underline underline-offset-4',
                attributes: const {'rel': 'noopener'},
                [_t(label), RawText(_out)],
              ),
          ]),
      ],
    );
  }

  /// An arrow after a link to another site.
  static const _out =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 12 12" fill="none" stroke="currentColor" stroke-width="1.25" class="ml-1.5 inline size-3" aria-hidden="true"><path d="M2 10 10 2M4 2h6v6"/></svg>';
}

/// A page of the guide, or its first page when [guide] is null. The groups
/// are at the side. On a phone they are below the text, and the first page
/// has them only one time.
class _GuidePage extends StatelessComponent {
  const _GuidePage(this.content, this.site, [this.guide]);

  final SiteContent content;
  final ProductSite site;
  final Guide? guide;

  static final _heading = RegExp('<h2 id="([^"]+)">(.*?)</h2>', dotAll: true);

  Map<String, List<Guide>> get _groups =>
      _byGroup(site.guides, (guide) => guide.group);

  String _address(Guide guide) =>
      '${content.base}/${site.docs.path}/${guide.slug}/';

  @override
  Component build(BuildContext context) => div(
    classes:
        'grid gap-x-12 px-6 pt-8 pb-16 sm:px-10 sm:pt-12 '
        'lg:grid-cols-[16rem_minmax(0,1fr)] xl:gap-x-24',
    [
      _side(_Words.of(content.locale).product.docs),
      // A long line of code must scroll, not make the column wider.
      article(classes: 'max-w-2xl min-w-0', [
        if (guide case final guide?)
          p(classes: 'mb-1 text-muted-foreground', [_t(guide.group)]),
        h1(classes: _sectionTitle, [_t(guide?.title ?? site.docs.title)]),
        div(classes: 'prose quiet mt-6', [
          RawText(guide?.html ?? site.docs.html),
        ]),
        if (guide == null)
          for (final MapEntry(key: group, value: guides) in _groups.entries)
            section(classes: 'mt-12', [
              h2(classes: 'text-lg font-medium', [_t(group)]),
              ul(classes: 'mt-3 divide-y border-y', [
                for (final other in guides)
                  li([
                    a(
                      href: _address(other),
                      classes:
                          'group grid gap-x-6 gap-y-0.5 py-3 '
                          'sm:grid-cols-[15rem_1fr]',
                      [
                        span(
                          classes:
                              'font-medium underline-offset-4 '
                              'group-hover:underline',
                          [_t(other.title)],
                        ),
                        span(classes: 'text-muted-foreground', [
                          _t(other.description),
                        ]),
                      ],
                    ),
                  ]),
              ]),
            ]),
      ]),
    ],
  );

  Component _side(String label) => nav(
    classes: guide == null
        ? 'hidden self-start text-sm lg:sticky lg:top-24 lg:block lg:max-h-[calc(100svh-7rem)] lg:overflow-y-auto'
        : 'order-last mt-16 self-start border-t pt-8 text-sm lg:sticky '
              'lg:top-24 lg:order-none lg:mt-0 lg:max-h-[calc(100svh-7rem)] '
              'lg:overflow-y-auto lg:border-0 lg:pt-1',
    attributes: {'aria-label': label, 'data-test': 'guide-menu'},
    [
      _link(
        site.docs.title,
        '${content.base}/${site.docs.path}/',
        current: guide == null,
      ),
      for (final MapEntry(key: group, value: guides) in _groups.entries)
        div(classes: 'mt-7', [
          p(classes: 'text-xs text-muted-foreground', [_t(group)]),
          ul(classes: 'mt-2.5 grid gap-2', [
            for (final other in guides)
              li([
                _link(
                  other.title,
                  _address(other),
                  current: other.slug == guide?.slug,
                ),
                if (other.slug == guide?.slug) _headings(other),
              ]),
          ]),
        ]),
    ],
  );

  Component _link(String label, String address, {required bool current}) => a(
    href: address,
    classes: current
        ? 'font-medium'
        : 'text-muted-foreground transition-colors hover:text-foreground',
    attributes: {if (current) 'aria-current': 'page'},
    [_t(label)],
  );

  Component _headings(Guide guide) => switch (_heading.allMatches(guide.html)) {
    final headings when headings.isNotEmpty => ul(
      classes: 'mt-2 ml-1 grid gap-1.5 border-l pl-4 text-[.8125rem]',
      [
        for (final heading in headings)
          li([
            a(
              href: '${_address(guide)}#${heading[1]}',
              classes: 'text-muted-foreground hover:text-foreground',
              [RawText(heading[2]!)],
            ),
          ]),
      ],
    ),
    _ => Component.fragment([]),
  };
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
                  h2(classes: 'mt-1 text-xl font-medium tracking-[-0.01em]', [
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
