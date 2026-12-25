import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('both languages have the same texts', () {
    Set<String> keys(String language) => {
      for (final key in (jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, dynamic>).keys)
        if (!key.startsWith('@')) key,
    };
    expect(keys('nl'), keys('en'));
  });
}
