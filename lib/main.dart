import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'services/media_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final support = await getApplicationSupportDirectory();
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
  runApp(
    ProviderScope(
      overrides: [
        mediaStoreProvider.overrideWithValue(
          MediaStore(Directory(p.join(support.path, 'media'))),
        ),
      ],
      child: const RecipeFlowApp(),
    ),
  );
}
