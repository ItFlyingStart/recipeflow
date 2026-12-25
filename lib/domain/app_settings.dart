/// Sizes the user can choose. The device setting wins when it is larger.
enum TextSize {
  device(1),
  large(1.3),
  extraLarge(1.6);

  const TextSize(this.scale);

  final double scale;
}

enum ThemeChoice { system, light, dark }

class AppSettings {
  const AppSettings({
    this.languageCode,
    this.theme = ThemeChoice.system,
    this.textSize = TextSize.device,
  });

  /// Languages the app is available in.
  static const languageCodes = ['en', 'nl'];

  /// Null follows the device language.
  final String? languageCode;
  final ThemeChoice theme;
  final TextSize textSize;
}
