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
      div(
        classes:
            'grid px-1.5 lg:grid-cols-[minmax(0,2fr)_minmax(0,1fr)] '
            'lg:gap-x-10',
        [
          div(
            classes: 'max-w-4xl px-4.5 pb-24 sm:px-8.5 lg:pb-40',
            attributes: const {'data-test': 'vision-text'},
            [
              article(classes: 'pt-12 lg:pt-[min(26svh,16rem)]', [
                h1(classes: 'rise $_sectionTitle text-muted-foreground', [
                  _t(content.vision.title),
                ]),
                div(classes: 'prose letter mt-1', [
                  RawText(content.vision.html),
                ]),
              ]),
              _Team(content, draft: draft),
            ],
          ),
          // Our own drawing. It stays on the screen while the text moves.
          _Stage(
            const [],
            classes:
                'order-first h-44 rounded-xl sm:h-64 lg:sticky lg:top-17 '
                'lg:order-none lg:h-[calc(100svh-5rem)]',
            position: 'object-[80%]',
            attributes: const {'data-test': 'vision-art'},
          ),
        ],
      ),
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
  Component build(BuildContext context) => section(
    id: 'team',
    classes: 'scroll-mt-20 pt-20 sm:pt-28',
    [
      h2(classes: 'text-lg text-muted-foreground sm:text-xl', [_t(part.title)]),
      // The portrait is the main element, so a person with no role and no bio
      // still fills the tile.
      ul(classes: 'mt-6 grid gap-x-6 gap-y-10 sm:grid-cols-2', [
        for (final person in part.items)
          li(
            attributes: const {'data-test': 'person'},
            [
              ShadCard(
                className: 'group h-full gap-0! rounded-none! border-0! bg-transparent! py-0! shadow-none!',
                [
                  ShadAvatar(
                    className:
                        'aspect-square size-auto! w-full rounded-xl! '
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
                  ShadCardContent(className: 'px-0! pt-4!', [
                    h3(classes: 'text-xl leading-tight font-medium', [
                      _t(person.name),
                    ]),
                    if (person.role ?? (draft ? words.roleToCome : null)
                        case final role?)
                      p(
                        classes:
                            'mt-2 text-base font-medium text-muted-foreground',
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
                ],
              ),
            ],
          ),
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
      section(id: 'community', classes: 'scroll-mt-16', [
        div(classes: _mosaic, [
          // One black panel in both color modes. The image has a black
          // background, so it shows no edge inside the panel.
          div(
            classes:
                'grid items-center overflow-hidden rounded-xl bg-black '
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
