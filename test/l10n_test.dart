import 'dart:io';

import 'package:dairy_delivery/core/l10n/strings_en.dart';
import 'package:dairy_delivery/core/l10n/strings_hi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Hindi has exactly the same keys as English', () {
    expect(stringsHi.keys.toSet().difference(stringsEn.keys.toSet()), isEmpty, reason: 'keys only in Hindi');
    expect(stringsEn.keys.toSet().difference(stringsHi.keys.toSet()), isEmpty, reason: 'keys missing in Hindi');
  });

  test('Hindi keeps every {placeholder} the English text has', () {
    final ph = RegExp(r'\{(\w+)\}');
    for (final key in stringsEn.keys) {
      final en = ph.allMatches(stringsEn[key]!).map((m) => m.group(1)).toSet();
      final hi = ph.allMatches(stringsHi[key]!).map((m) => m.group(1)).toSet();
      expect(hi, en, reason: 'placeholders differ for $key');
    }
  });

  test('every literal tr(\'key\') used in the code exists in English', () {
    final used = <String>{};
    final call = RegExp(r"tr\(\s*'([a-zA-Z0-9_.]+)'");
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      used.addAll(call.allMatches(f.readAsStringSync()).map((m) => m.group(1)!));
    }
    expect(used.difference(stringsEn.keys.toSet()), isEmpty);
  });
}
