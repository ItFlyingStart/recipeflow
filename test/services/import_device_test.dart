import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/services/import_device.dart';

void main() {
  test('reads text files in new and old encodings only', () {
    expect(decodeText(utf8.encode('crème ½')), 'crème ½');
    expect(decodeText(latin1.encode('crème ½')), 'crème ½');
    expect(() => decodeText([80, 75, 3, 4, 0, 0]), throwsFormatException);
  });
}
