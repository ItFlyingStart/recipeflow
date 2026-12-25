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
