part of 'site.dart';

/// The page at `/projects/`: each product and open source project.
class ProjectsPage extends StatelessComponent {
  const ProjectsPage(this.content, {required this.draft, super.key});

  final SiteContent content;
  final bool draft;

  @override
  Component build(BuildContext context) {
    final page = content.projectsPage;
    return _Shell(
      content,
      title: '${page.title} | NakamaDevs',
      description: page.description,
      draft: draft,
      path: page.path,
      children: [
        section(classes: '$_wrap py-20 sm:py-28', [
          h1(classes: _pageTitle, [_t(page.title)]),
          if (page.html.isNotEmpty)
            div(classes: 'mt-6 max-w-2xl text-xl text-muted-foreground', [
              RawText(page.html),
            ]),
          _ProjectCards(content),
        ]),
      ],
    );
  }
}

/// The projects on the home page.
class _ProjectsPart extends StatelessComponent {
  const _ProjectsPart(this.content);

  final SiteContent content;

  @override
  Component build(BuildContext context) =>
      section(id: 'projects', classes: 'scroll-mt-16', [
        h2(classes: '$_sectionTitle px-7.5 pt-20 sm:px-11.5 sm:pt-28', [
          _t(content.projects.title),
        ]),
        _ProjectCards(content, compact: true),
      ]);
}

/// One large card for each project: its UI when it has a site, or its icon.
class _ProjectCards extends StatelessComponent {
  const _ProjectCards(this.content, {this.compact = false});

  final SiteContent content;

  /// True for one row of small panels, with the icons only.
  final bool compact;

  static const _tones = [
    'bg-brand-mint/50 dark:bg-brand-mint/20',
    'bg-brand-yellow/50 dark:bg-brand-yellow/20',
    'bg-brand-coral/40 dark:bg-brand-coral/20',
    'bg-secondary',
  ];

  @override
  Component build(BuildContext context) => ul(
    classes: compact
        ? '$_mosaic mt-8 sm:grid-cols-2 lg:grid-cols-4'
        : 'mt-14 grid gap-1.5 md:grid-cols-2',
    [
      for (final (index, project) in content.projects.items.indexed)
        li([
          ShadCard(
            className:
                'lift relative h-full gap-0! overflow-hidden border-0! '
                'bg-muted! py-0! shadow-none!',
            [
              if (content.siteOf(project) case final site? when !compact)
                _Stage(classes: 'aspect-[16/10]', [
                  div(classes: 'absolute inset-x-[8%] top-[14%]', [
                    _Window(_Screen(site.picture)),
                  ]),
                ])
              else
                div(
                  classes:
                      'flex aspect-[16/10] items-center justify-center '
                      '${_tones[index % _tones.length]}',
                  [
                    img(
                      src: '/${project.icon}',
                      alt: '',
                      loading: MediaLoading.lazy,
                      classes: 'size-28 drop-shadow-xl sm:size-36',
                    ),
                  ],
                ),
              ShadCardContent(className: compact ? 'p-6!' : 'p-6! sm:p-8!', [
                ShadBadge(variant: BadgeVariant.secondary, [_t(project.kind)]),
                h3(
                  classes: 'mt-4 text-xl leading-snug font-medium tracking-[-0.01em]',
                  [
                    a(
                      href: content.addressOf(project),
                      // The link covers the card, so the whole card is
                      // one target.
                      classes: 'after:absolute after:inset-0 hover:underline',
                      attributes: {
                        if (content.addressOf(project) == project.url)
                          'rel': 'noopener',
                      },
                      [_t(project.title)],
                    ),
                  ],
                ),
                div(classes: 'text-lg leading-snug text-muted-foreground', [
                  RawText(project.html),
                ]),
              ]),
            ],
          ),
        ]),
    ],
  );
}
