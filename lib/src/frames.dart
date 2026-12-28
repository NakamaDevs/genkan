part of 'site.dart';

/// A part of a page on the evening hills, our own drawing in `web/art/`.
class _Stage extends StatelessComponent {
  const _Stage(
    this.children, {
    this.classes = '',
    this.position = '',
    this.attributes,
  });

  final List<Component> children;
  final String classes;

  /// The classes that select the part of the drawing in a tall panel.
  final String position;
  final Map<String, String>? attributes;

  static const _hills = 'absolute inset-0 -z-10 size-full object-cover';

  @override
  Component build(BuildContext context) => div(
    classes: 'relative isolate overflow-hidden $classes',
    attributes: attributes,
    [
      for (final (file, classes) in [
        ('dusk-light', '$_hills $position dark:hidden'),
        ('dusk-dark', '$_hills $position hidden dark:block'),
      ])
        img(
          src: '/art/$file.svg',
          alt: '',
          loading: MediaLoading.lazy,
          classes: classes,
        ),
      ...children,
    ],
  );
}

/// A picture of the UI, in the colors of the page. [ratio] keeps its place
/// before the file arrives.
class _Screen extends StatelessComponent {
  const _Screen(
    this.picture, {
    this.ratio = 'aspect-[1200/760]',
    this.position = 'object-top',
  });

  final Picture picture;
  final String ratio;

  /// The part that stays when the picture has another ratio.
  final String position;

  @override
  Component build(BuildContext context) {
    final frame = 'block w-full object-cover $position $ratio';
    return Component.fragment([
      // The browser does not load a picture that is hidden and lazy.
      img(
        src: '/${picture.light}',
        alt: picture.alt,
        loading: MediaLoading.lazy,
        classes: picture.dark == null ? frame : '$frame dark:hidden',
      ),
      if (picture.dark case final dark?)
        img(
          src: '/$dark',
          alt: picture.alt,
          loading: MediaLoading.lazy,
          classes: '$frame hidden dark:block',
        ),
    ]);
  }
}

/// [still], with the live demo at [address] above it. The frame is in a
/// template, so the browser does nothing with it. `web/theme.js` puts it on
/// the page when the reader can use it. [width] is the smallest width that
/// the app gets: a smaller frame shows it at a smaller scale.
class _Live extends StatelessComponent {
  const _Live(
    this.still, {
    required this.address,
    required this.title,
    required this.page,
    required this.skip,
    required this.width,
  });

  final Component still;

  /// Null when the product has no demo: then only [still] shows.
  final String? address;
  final String title;

  /// The address of the page around the frame.
  final String page;

  /// The words of the link that skips the frame.
  final String skip;
  final int width;

  @override
  Component build(BuildContext context) {
    final address = this.address;
    if (address == null) return still;
    final end =
        'after-${title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-')}';
    return div(
      classes: 'live',
      attributes: {'data-live': '$width'},
      [
        div(classes: 'live-still', [still]),
        Component.element(
          tag: 'template',
          children: [
            a(href: '$page#$end', classes: 'live-skip', [_t(skip)]),
            Component.element(
              tag: 'iframe',
              attributes: {
                'src': address,
                'title': title,
                'loading': 'lazy',
                'sandbox': 'allow-scripts allow-same-origin allow-forms',
              },
            ),
            span(id: end, attributes: const {'tabindex': '-1'}, []),
          ],
        ),
      ],
    );
  }
}

/// A window of a computer around [child]. [night] keeps it dark in both
/// color modes, for a terminal.
class _Window extends StatelessComponent {
  const _Window(this.child, {this.night = false});

  final Component child;
  final bool night;

  @override
  Component build(BuildContext context) => div(
    classes:
        'w-full overflow-hidden rounded-xl shadow-2xl ring-1 '
        '${night ? 'bg-ink text-white ring-white/15' : 'bg-card ring-black/10 dark:ring-white/20'}',
    [
      div(
        classes: 'flex h-7 items-center gap-1.5 px-3.5 sm:h-9 sm:gap-2 sm:px-4',
        attributes: const {'aria-hidden': 'true'},
        [
          for (var dot = 0; dot < 3; dot++)
            span(
              classes:
                  'size-2 rounded-full sm:size-2.5 '
                  '${night ? 'bg-white/25' : 'bg-foreground/20'}',
              [],
            ),
        ],
      ),
      child,
    ],
  );
}

/// The product on a computer, with a phone in front of it.
class _Devices extends StatelessComponent {
  const _Devices(this.site);

  final ProductSite site;

  @override
  Component build(BuildContext context) => div(classes: 'relative pr-[9%]', [
    _Window(_Screen(site.picture)),
    div(classes: 'absolute right-0 bottom-0 w-[27%] sm:w-[23%]', [
      _Phone(site.phone),
    ]),
  ]);
}

/// A phone around [picture]. [live] can put the demo above it.
class _Phone extends StatelessComponent {
  const _Phone(this.picture, {this.live});

  final Picture picture;
  final Component Function(Component still)? live;

  @override
  Component build(BuildContext context) => div(
    classes:
        'overflow-hidden rounded-2xl border-4 border-ink bg-ink shadow-2xl '
        'ring-1 ring-white/25 sm:rounded-[2.25rem] sm:border-8',
    [
      switch (_Screen(picture, ratio: 'aspect-[390/800]')) {
        final still => live?.call(still) ?? still,
      },
    ],
  );
}
