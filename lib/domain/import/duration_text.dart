import '../quantity.dart';

const _spoken = {
  r'(?:half an hour|(?:een )?half ?uur)': '30 min',
  r'(?:an hour and a half|anderhalf uur)': '90 min',
  r'(?:(?:een )?kwartier(?:tje)?|a quarter of an hour)': '15 min',
  r'(?:an|one|een|één) (?:hour|uur)': '60 min',
  r'(?:a|one|een|één) (?:minute|minuut)': '1 min',
};

final _duration = RegExp(
  r'(\d+(?:[.,]\d+)?[½¼¾]?|[½¼¾])(?:\s*(?:-|–|to|tot|à)\s*\d+(?:[.,]\d+)?)?\s*'
  r'(hours?|hrs?|uur|uren|h|minutes?|mins?|minuten|minuut|min|m|seconds?|'
  r'secs?|seconden|sec)(?![a-zà-ÿ])',
  caseSensitive: false,
);

/// The durations in [text], in seconds. "1 hour 20 minutes" is one duration;
/// of "10 to 12 minutes" it takes the first, when it is time to look.
List<int> durationsIn(String text) {
  var plain = text;
  for (final MapEntry(key: words, value: digits) in _spoken.entries) {
    plain = plain.replaceAll(
      RegExp('(?<![a-zà-ÿ])$words(?![a-zà-ÿ])', caseSensitive: false),
      digits,
    );
  }
  final result = <int>[];
  var end = -1;
  var lastUnit = 0;
  for (final match in _duration.allMatches(plain)) {
    final unit = switch (match[2]!.toLowerCase()[0]) {
      'h' || 'u' => 3600,
      'm' => 60,
      _ => 1,
    };
    final amount = parseQuantity(match[1]!);
    if (amount == null) continue;
    final seconds = (amount * unit).round();
    final joined =
        result.isNotEmpty &&
        unit < lastUnit &&
        RegExp(r'^\s*(?:and|en|,)?\s*$')
            .hasMatch(plain.substring(end, match.start));
    joined ? result.last += seconds : result.add(seconds);
    end = match.end;
    lastUnit = unit;
  }
  return result;
}
