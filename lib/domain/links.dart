/// The address when [text] is a complete https address, else null.
Uri? parseHttps(String text) {
  final uri = Uri.tryParse(text.trim());
  return uri != null &&
          uri.isScheme('https') &&
          uri.host.contains('.') &&
          uri.userInfo.isEmpty
      ? uri
      : null;
}

/// A short name for a link: the name of the website.
String linkName(String url) {
  final host = Uri.tryParse(url)?.host ?? '';
  return switch (host.startsWith('www.') ? host.substring(4) : host) {
    '' => url,
    'youtube.com' || 'm.youtube.com' || 'youtu.be' => 'YouTube',
    final name => name,
  };
}

/// The id of the video when [text] is a link to one on YouTube, else null.
/// Only the exact addresses of YouTube count, so look-alikes do not.
String? youtubeId(String text) {
  final uri = parseHttps(text);
  if (uri == null || uri.port != 443) return null;
  final path = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  final id = switch ((uri.host, path)) {
    ('youtu.be', [final id]) => id,
    (
      'youtube.com' || 'www.youtube.com' || 'm.youtube.com',
      ['shorts' || 'live', final id],
    ) =>
      id,
    ('youtube.com' || 'www.youtube.com' || 'm.youtube.com', ['watch']) =>
      uri.queryParameters['v'],
    _ => null,
  };
  return id != null && RegExp(r'^[\w-]{11}$').hasMatch(id) ? id : null;
}

/// The plain address of a YouTube video, optionally at a moment in it.
String youtubeUrl(String id, {Duration? at}) =>
    'https://www.youtube.com/watch?v=$id'
    '${at == null ? '' : '&t=${at.inSeconds}s'}';
