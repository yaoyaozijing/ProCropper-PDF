import '../l10n/app_localizations.dart';

/// Which pages of a group are odd or even. Logic compares this value; the
/// localized text is only produced for display ([label]).
enum PageParity {
  odd,
  even,
  mixed;

  static PageParity ofPage(int pageNumber) =>
      pageNumber.isEven ? PageParity.even : PageParity.odd;

  static PageParity ofPages(Iterable<int> pages) {
    final hasOdd = pages.any((page) => page.isOdd);
    final hasEven = pages.any((page) => page.isEven);
    if (hasOdd && hasEven) {
      return PageParity.mixed;
    }
    return hasEven ? PageParity.even : PageParity.odd;
  }

  static PageParity combine(Iterable<PageParity> values) {
    final distinct = values.toSet();
    return distinct.length == 1 ? distinct.first : PageParity.mixed;
  }

  String get label => switch (this) {
        PageParity.odd => L10n.current.odd,
        PageParity.even => L10n.current.even,
        PageParity.mixed => L10n.current.mixed,
      };
}
