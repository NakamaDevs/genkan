part of 'site.dart';

String _englishDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

String _spanishDate(DateTime date) {
  const months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];
  return '${date.day} de ${months[date.month - 1]} de ${date.year}';
}

/// A date, as a reader of the language writes it.
class _Day extends StatelessComponent {
  const _Day(this.date, this.words);

  final DateTime date;
  final _Words words;

  @override
  Component build(BuildContext context) => Component.element(
    tag: 'time',
    classes: 'text-sm text-muted-foreground',
    attributes: {'datetime': date.toIso8601String().substring(0, 10)},
    children: [_t(words.date(date))],
  );
}

/// The date and the author of an article.
class _Byline extends StatelessComponent {
  const _Byline(this.update, this.words);

  final Update update;
  final _Words words;

  @override
  Component build(BuildContext context) => p(
    classes: 'text-sm text-muted-foreground',
    [_Day(update.date, words), _t(' · ${update.author}')],
  );
}

/// The page at `/updates/`: each article, the newest first.
class UpdatesPage extends StatelessComponent {
  const UpdatesPage(this.content, {required this.draft, super.key});

  /// The content must have [SiteContent.updates].
  final SiteContent content;
  final bool draft;

  @override
  Component build(BuildContext context) {
    final updates = content.updates!;
    return _Shell(
      content,
      title: '${updates.page.title} | NakamaDevs',
      description: updates.page.description,
      draft: draft,
      path: updates.page.path,
      children: [
        section(classes: '$_wrap py-20 sm:py-28', [
          h1(classes: _pageTitle, [_t(updates.page.title)]),
          if (updates.page.html.isNotEmpty)
            div(classes: 'prose mt-6', [RawText(updates.page.html)]),
          ul(classes: 'mt-16 grid gap-20', [
            for (final update in updates.items)
              li(
                classes:
                    'group relative grid items-center gap-8 '
                    'lg:grid-cols-[3fr_2fr] lg:gap-14',
                [
                  div(classes: 'lift overflow-hidden rounded-2xl border', [
                    _Screen(update.cover, ratio: 'aspect-video'),
                  ]),
                  div([
                    _Byline(update, _Words.of(content.locale)),
                    h2(
                      classes:
                          'mt-3 text-4xl leading-tight font-bold '
                          'tracking-tight sm:text-5xl',
                      [
                        a(
                          href: '${content.base}/${update.path}/',
                          classes:
                              'after:absolute after:inset-0 hover:underline',
                          [_t(update.title)],
                        ),
                      ],
                    ),
                    if (update.description case final text?)
                      p(classes: 'mt-4 text-lg text-muted-foreground', [
                        _t(text),
                      ]),
                  ]),
                ],
              ),
          ]),
        ]),
      ],
    );
  }
}

/// One article at `/updates/<slug>/`.
class UpdatePage extends StatelessComponent {
  const UpdatePage(this.content, this.update, {required this.draft, super.key});

  /// The content must have [SiteContent.updates], with [update] in it.
  final SiteContent content;
  final Update update;
  final bool draft;

  static const _link = 'font-medium underline underline-offset-4';

  @override
  Component build(BuildContext context) {
    final words = _Words.of(content.locale);
    final items = content.updates!.items;
    final previous = items.skip(items.indexOf(update) + 1).firstOrNull;
    return _Shell(
      content,
      title: '${update.title} | NakamaDevs',
      description: update.description,
      draft: draft,
      path: update.path,
      children: [
        _Article(
          title: update.title,
          html: update.html,
          before: [
            div(classes: 'mb-10 overflow-hidden rounded-2xl border', [
              _Screen(update.cover, ratio: 'aspect-video'),
            ]),
            _Byline(update, words),
          ],
          after: [
            div(classes: 'mt-16 flex flex-wrap gap-6 border-t pt-8 text-sm', [
              if (previous != null)
                p(classes: 'mr-auto', [
                  span(classes: 'block text-muted-foreground', [
                    _t(words.previousArticle),
                  ]),
                  a(href: '${content.base}/${previous.path}/', classes: _link, [
                    _t(previous.title),
                  ]),
                ]),
              a(href: '${content.base}/updates/', classes: _link, [
                _t(words.allArticles),
              ]),
            ]),
          ],
        ),
      ],
    );
  }
}
