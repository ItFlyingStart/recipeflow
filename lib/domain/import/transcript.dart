/// Something said at a moment in a video.
class TranscriptPart {
  const TranscriptPart(this.start, this.text);

  final Duration start;
  final String text;
}

const _entities = {
  '&amp;': '&',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&#39;': "'",
  '&nbsp;': ' ',
};

final _cue = RegExp(
  r'^\s*(?:(\d+):)?(\d{1,2}):(\d{2})[.,]\d{1,3}\s*-->\s*[\d:.,]+',
);
final _stamp = RegExp(r'^\s*\(?(?:(\d+):)?(\d{1,2}):(\d{2})\)?(?:\s+(.+))?$');

/// Reads SRT and VTT subtitles, and the transcript that YouTube shows, in
/// which every part starts with a time. Returns null for any other text.
List<TranscriptPart>? parseTranscript(String text) {
  final lines = text.replaceAll('\r\n', '\n').split(RegExp('[\r\n]'));
  final subtitles = lines.any(_cue.hasMatch);
  if (!subtitles && lines.where(_stamp.hasMatch).length < 3) return null;

  final parts = <TranscriptPart>[];
  Duration? start;
  final words = <String>[];
  String? last;
  void finish() {
    if (start != null && words.isNotEmpty) {
      parts.add(TranscriptPart(start, words.join(' ')));
    }
    words.clear();
  }

  for (final (n, line) in lines.indexed) {
    final time = (subtitles ? _cue : _stamp).firstMatch(line);
    if (time != null) {
      finish();
      start = Duration(
        hours: int.parse(time[1] ?? '0'),
        minutes: int.parse(time[2]!),
        seconds: int.parse(time[3]!),
      );
      if (subtitles || time[4] == null) continue;
    }
    if (subtitles) {
      if (line.trim().isEmpty) {
        finish();
        start = null;
      }
      // The number of the next subtitle.
      if (RegExp(r'^\s*\d+\s*$').hasMatch(line) &&
          n + 1 < lines.length &&
          _cue.hasMatch(lines[n + 1])) {
        continue;
      }
    }
    if (start == null) continue;
    final plain = _plain(time == null ? line : time[4]!);
    // Automatic subtitles repeat the previous line while it scrolls away.
    if (plain.isEmpty || plain == last) continue;
    words.add(plain);
    last = plain;
  }
  finish();
  return parts.isEmpty ? null : parts;
}

String _plain(String line) => line
    .replaceAll(RegExp(r'<[^>]*>|\{[^}]*\}'), '')
    .replaceAllMapped(
      RegExp(r'&(?:amp|lt|gt|quot|nbsp|#39);'),
      (m) => _entities[m[0]]!,
    )
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
