part of 'site.dart';

/// The page at `/vision/`: the plan, the team, and the community part when
/// the content has one.
class VisionPage extends StatelessComponent {
  const VisionPage(this.content, {required this.draft, super.key});

  final SiteContent content;
  final bool draft;

  @override
  Component build(BuildContext context) => _Shell(
    content,
    title: '${content.vision.title} | NakamaDevs',
    description: content.vision.description,
    draft: draft,
    path: content.vision.path,
    children: [
      _Article(title: content.vision.title, html: content.vision.html),
      div(classes: 'border-t', [_Team(content, draft: draft)]),
      if (content.community case final community?)
        _CommunityPart(community, _Words.of(content.locale), draft: draft),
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
  ) => section(id: 'team', classes: '$_wrap scroll-mt-16 py-28 sm:py-40', [
    h2(classes: _sectionTitle, [_t(part.title)]),
    // One large tile for each person. The portrait is the main element,
    // so a person with no role and no bio still fills the tile.
    ul(classes: 'mt-14 grid gap-8 sm:grid-cols-2', [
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
        div(classes: '$_wrap py-28 sm:py-40', [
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
