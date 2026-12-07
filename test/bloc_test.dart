import 'package:dairy_delivery/core/database/app_database.dart';
import 'package:dairy_delivery/core/database/settings_local_data_source.dart';
import 'package:dairy_delivery/core/l10n/locale_cubit.dart';
import 'package:dairy_delivery/core/theme/theme_cubit.dart';
import 'package:dairy_delivery/shared/bloc/async_cubit.dart';
import 'package:dairy_delivery/shared/bloc/notice.dart';
import 'package:dairy_delivery/shared/bloc/simple_cubits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('theme and language choices are written to SQLite and restored by a new cubit', () async {
    final db = await AppDatabase.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    final settings = SettingsLocalDataSource(db);

    final theme = ThemeCubit(settings);
    final lang = LocaleCubit(settings);
    await theme.set(ThemeMode.dark);
    await lang.set(const Locale('hi'));

    final theme2 = ThemeCubit(settings);
    final lang2 = LocaleCubit(settings);
    await theme2.load();
    await lang2.load();
    expect(theme2.state, ThemeMode.dark);
    expect(lang2.state, const Locale('hi'));
    await db.close();
  });

  test('AsyncCubit goes loading -> data, and loading -> error with a retry', () async {
    var fail = true;
    final cubit = AsyncCubit<int>(() async => fail ? throw StateError('boom') : 42);
    expect(cubit.state.status, LoadStatus.loading);
    await cubit.load();
    expect(cubit.state.status, LoadStatus.error);
    fail = false;
    await cubit.load();
    expect(cubit.state.status, LoadStatus.data);
    expect(cubit.state.data, 42);
    await cubit.close();
  });

  test('two identical notices in a row are still different states', () {
    expect(Notice.success('Saved'), isNot(Notice.success('Saved')));
  });

  test('MonthCubit moves across year boundaries', () {
    final m = MonthCubit(DateTime.utc(2026, 12, 1))..shift(1);
    expect(m.state, DateTime.utc(2027, 1, 1));
    m.shift(-2);
    expect(m.state, DateTime.utc(2026, 11, 1));
  });
}
