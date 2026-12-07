import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../database/settings_local_data_source.dart';

/// Light / dark / follow-the-phone. The choice is remembered in SQLite.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._settings) : super(ThemeMode.system);

  static const _key = 'theme_mode';
  final SettingsLocalDataSource _settings;

  Future<void> load() async {
    final saved = await _settings.get(_key);
    emit(ThemeMode.values.firstWhere((m) => m.name == saved, orElse: () => ThemeMode.system));
  }

  Future<void> set(ThemeMode mode) async {
    emit(mode);
    await _settings.put(_key, mode.name);
  }
}
