import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'strings_en.dart';
import 'strings_hi.dart';

/// English + Hindi text. Every visible string is a key in strings_en.dart / strings_hi.dart.
/// Use `context.tr('home.title')`, or `context.tr('home.hello', {'name': 'Asha'})` for {placeholders}.
/// A missing Hindi key falls back to English, and test/l10n_test.dart fails if any key is missing.
///
/// Text that comes from the server (the cutoff explanation, notification bodies, offer names) stays in
/// English; the server does not translate yet.
class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [Locale('en'), Locale('hi')];
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) => Localizations.of<AppLocalizations>(context, AppLocalizations) ?? AppLocalizations(const Locale('en'));

  Map<String, String> get _table => locale.languageCode == 'hi' ? stringsHi : stringsEn;

  String tr(String key, [Map<String, Object?> args = const {}]) {
    var text = _table[key] ?? stringsEn[key] ?? key;
    args.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
    return text;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en' || locale.languageCode == 'hi';

  @override
  Future<AppLocalizations> load(Locale locale) => SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}

extension TrX on BuildContext {
  String tr(String key, [Map<String, Object?> args = const {}]) => AppLocalizations.of(this).tr(key, args);
}
