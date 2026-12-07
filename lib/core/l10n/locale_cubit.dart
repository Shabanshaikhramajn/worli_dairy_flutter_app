import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../database/settings_local_data_source.dart';

/// The chosen language, remembered in SQLite. Also points intl's date formatting at it.
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._settings) : super(const Locale('en'));

  static const _key = 'app_language';
  final SettingsLocalDataSource _settings;

  Future<void> load() async {
    final saved = await _settings.get(_key);
    if (saved == 'hi' || saved == 'en') _apply(Locale(saved!));
  }

  Future<void> set(Locale locale) async {
    _apply(locale);
    await _settings.put(_key, locale.languageCode);
  }

  void _apply(Locale locale) {
    Intl.defaultLocale = locale.languageCode;
    emit(locale);
  }
}
