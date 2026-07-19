import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

AppLocalizations resolveAppLocalizations(Locale requestedLocale) {
  final supportedLocale = AppLocalizations.supportedLocales.firstWhere(
    (locale) => locale.languageCode == requestedLocale.languageCode,
    orElse: () => const Locale('en'),
  );
  return lookupAppLocalizations(supportedLocale);
}
