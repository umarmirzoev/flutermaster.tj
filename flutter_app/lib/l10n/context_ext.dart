import 'package:flutter/widgets.dart';
import 'package:master_chas/l10n/app_localizations.dart';

extension AppL10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
