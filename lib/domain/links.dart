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
