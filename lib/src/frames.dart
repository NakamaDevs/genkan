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
  const _Screen(this.picture, {this.ratio = 'aspect-[1200/760]'});

  final Picture picture;
  final String ratio;

  @override
  Component build(BuildContext context) {
    final frame = 'block w-full object-cover object-top $ratio';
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

/// A phone around [picture].
class _Phone extends StatelessComponent {
  const _Phone(this.picture);

  final Picture picture;

  @override
  Component build(BuildContext context) => div(
    classes:
        'overflow-hidden rounded-2xl border-4 border-ink bg-ink shadow-2xl '
        'ring-1 ring-white/25 sm:rounded-[2.25rem] sm:border-8',
    [_Screen(picture, ratio: 'aspect-[390/800]')],
  );
}
