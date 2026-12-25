import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (font, file) in const [
      ('Cormorant Garamond', 'OFL-CormorantGaramond'),
      ('Inter', 'OFL-Inter'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$file.txt'));
    }
  });
  runApp(const ProviderScope(child: RecipeFlowApp()));
}
