import 'package:flutter_test/flutter_test.dart';
import 'package:recipeflow/domain/cooking.dart';

void main() {
  test('writes the time left', () {
    for (final (duration, text) in [
      (const Duration(seconds: 5), '0:05'),
      (const Duration(minutes: 10), '10:00'),
      (const Duration(milliseconds: 59001), '1:00'),
      (const Duration(milliseconds: 1), '0:01'),
      (Duration.zero, '0:00'),
      (const Duration(hours: 1, minutes: 2, seconds: 3), '1:02:03'),
      (const Duration(seconds: -65), '1:05'),
    ]) {
      expect(formatClock(duration), text);
    }
  });
}
