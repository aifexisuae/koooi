import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every user-facing string must exist in all four ARB files.
void main() {
  test('ARB files have the same keys', () {
    Set<String> keys(String locale) {
      final map = jsonDecode(
        File('lib/l10n/app_$locale.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      return map.keys.where((k) => !k.startsWith('@')).toSet();
    }

    final en = keys('en');
    for (final locale in ['ml', 'hi', 'ar']) {
      expect(keys(locale), en, reason: 'app_$locale.arb differs from en');
    }
  });
}
