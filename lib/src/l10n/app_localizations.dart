// Entry point for app strings. The strings themselves live in the ARB files
// under arb/ (one per language); `flutter gen-l10n` (run automatically by
// `flutter pub get` / builds) generates the AppLocalizations class in gen/.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// Access to the strings outside the widget tree (services, models,
/// controllers). Tracks the locale the app resolved via [delegate].
abstract final class L10n {
  static AppLocalizations current = lookupAppLocalizations(const Locale('zh'));

  /// Use instead of AppLocalizations.delegate so [current] follows the app.
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _TrackingDelegate();
}

class _TrackingDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _TrackingDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppLocalizations> load(Locale locale) {
    final value = lookupAppLocalizations(locale);
    L10n.current = value;
    return SynchronousFuture<AppLocalizations>(value);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

extension AppLocalizationsBuildContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Multi-line texts assembled from single-line ARB messages.
extension GroupingReasonText on AppLocalizations {
  String groupingReason({
    required String parityLabel,
    required String layoutLabel,
    required int roundedWidth,
    required int roundedHeight,
    required int pageCount,
    required bool smartGroupingApplied,
    required bool containsOutlierPage,
  }) {
    return [
      reasonParity(parityLabel),
      reasonSizeBucket(roundedWidth, roundedHeight),
      reasonLayout(layoutLabel),
      reasonPageCount(pageCount),
      smartGroupingApplied ? reasonSmartSplit : reasonBasicOnly,
      if (containsOutlierPage) reasonOutlierNote,
    ].join('\n');
  }

  String manualGroupingReason({
    required String parityLabel,
    required int roundedWidth,
    required int roundedHeight,
    required int pageCount,
  }) {
    return [
      reasonParity(parityLabel),
      reasonSizeBucket(roundedWidth, roundedHeight),
      reasonPageCount(pageCount),
      reasonManualSplit,
    ].join('\n');
  }
}
