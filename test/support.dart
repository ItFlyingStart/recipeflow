import 'dart:io';

import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show AxisDirection, Scrollable;
import 'package:path/path.dart' as p;
import 'package:recipeflow/app/app.dart';
import 'package:recipeflow/app/providers.dart';
import 'package:recipeflow/data/database.dart';
import 'package:recipeflow/domain/recipe.dart';
import 'package:recipeflow/domain/recipe_types.dart';
import 'package:recipeflow/services/backup_service.dart';
import 'package:recipeflow/services/bell.dart';
import 'package:recipeflow/services/import_device.dart';
import 'package:recipeflow/services/media_picker.dart';
import 'package:recipeflow/services/media_store.dart';
import 'package:recipeflow/services/notifications.dart';
import 'package:recipeflow/services/screen_lock.dart';

AppDatabase memoryDatabase() {
  final db = AppDatabase(
    // Closing streams at once leaves no timers behind in widget tests.
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  return db;
}

/// Shows the app on a phone, unless the test has chosen another screen.
Future<void> pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  TimerNotifications? notifications,
  Bell? bell,
  ScreenLock? screenLock,
  MediaStore? mediaStore,
  MediaPicker? mediaPicker,
  BackupFiles? backupFiles,
  ImportDevice? importDevice,
  List<Override> overrides = const [],
}) async {
  if (tester.view.devicePixelRatio != 1) {
    tester.view
      ..physicalSize = const Size(411, 890)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        notificationsProvider.overrideWithValue(
          notifications ?? FakeNotifications(),
        ),
        bellProvider.overrideWithValue(bell ?? FakeBell()),
        screenLockProvider.overrideWithValue(screenLock ?? FakeScreenLock()),
        mediaStoreProvider.overrideWithValue(mediaStore ?? FakeMediaStore()),
        mediaPickerProvider.overrideWithValue(mediaPicker ?? FakeMediaPicker()),
        backupFilesProvider.overrideWithValue(backupFiles ?? FakeBackupFiles()),
        importDeviceProvider.overrideWithValue(
          importDevice ?? FakeImportDevice(),
        ),
        ...overrides,
      ],
      child: const RecipeFlowApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class FakeNotifications implements TimerNotifications {
  /// Planned notifications by id.
  final planned = <int, DateTime>{};
  bool allowed = true;
  bool exact = true;
  int permissionRequests = 0;
  void Function()? open;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed;
  }

  @override
  Future<bool> isExact() async => exact;

  @override
  Future<void> requestExact() async => exact = true;

  @override
  Future<void> schedule(
    int id,
    DateTime at, {
    required String title,
    required String body,
    required String channel,
    required String channelInfo,
  }) async => planned[id] = at;

  @override
  Future<void> cancel(int id) async => planned.remove(id);

  @override
  Future<void> listen(void Function() onOpen) async => open = onOpen;
}

class FakeBell implements Bell {
  bool ringing = false;

  @override
  Future<void> ring() async => ringing = true;

  @override
  Future<void> stop() async => ringing = false;
}

class FakeScreenLock implements ScreenLock {
  bool on = false;

  @override
  Future<void> keepOn(bool on) async => this.on = on;
}

/// Touches no files, as those never finish in the fake time of widget tests.
class FakeMediaStore extends MediaStore {
  FakeMediaStore() : super(Directory('no such folder'));

  /// The existing names.
  final files = <String>{};

  @override
  Future<String> addPhoto(File source) async => _store(source);

  @override
  Future<String> addVideo(File source) async => _store(source);

  @override
  Future<void> addBytes(String name, Uint8List bytes) async => files.add(name);

  String _store(File source) {
    final name = 'stored-${p.basename(source.path)}';
    files.add(name);
    return name;
  }

  @override
  Future<void> cleanUp(Set<String> used) async =>
      files.removeWhere((name) => !used.contains(name));
}

class FakeBackupFiles implements BackupFiles {
  /// The last saved backup, which is also the one that opens next.
  List<int>? bytes;

  @override
  Future<bool> save(File backup, String name) async {
    bytes = backup.readAsBytesSync();
    return true;
  }

  @override
  Future<bool> open(File target) async {
    if (bytes == null) return false;
    target.writeAsBytesSync(bytes!);
    return true;
  }
}

class FakeImportDevice implements ImportDevice {
  FakeImportDevice({this.status = AiStatus.unavailable, this.shared});

  AiStatus status;

  /// What another app shared before this app started.
  String? shared;
  void Function(String text)? share;
  String photoText = '';
  String? fileText;

  /// The answer of the model.
  Future<String> Function(String prompt)? answer;
  bool cancelled = false;

  @override
  Future<String> readPhoto(File photo) async => photoText;

  @override
  Future<String?> pickTextFile() async => fileText;

  @override
  Future<AiStatus> aiStatus() async => status;

  @override
  Future<void> downloadAi() async => status = AiStatus.available;

  @override
  Future<String> askAi(String prompt) => answer!(prompt);

  @override
  Future<void> cancelAi() async => cancelled = true;

  @override
  Future<void> listen(void Function(String text) onText) async {
    share = onText;
    if (shared case final text?) onText(text);
  }
}

class FakeMediaPicker implements MediaPicker {
  /// What the user picks next; null cancels.
  File? next;
  File? lost;

  @override
  Future<File?> photo({required bool camera}) async => next;

  @override
  Future<File?> video({required bool camera}) async => next;

  @override
  Future<({File file, bool isVideo})?> recoverLost() async => switch (lost) {
    null => null,
    final file => (file: file, isVideo: false),
  };

  @override
  Future<void> clearTemporary() async {}
}

/// A video of [size] bytes, without needing a real one.
class FakeFile extends Fake implements File {
  FakeFile(this.path, this.size);

  @override
  final String path;
  final int size;

  @override
  Future<int> length() async => size;
}

/// A recipe that uses every field.
Recipe fullRecipe({String title = 'Tomato soup', String? titleNl}) {
  final tomatoes = Ingredient(
    name: LocalText(en: 'Tomatoes', nl: 'Tomaten'),
    quantity: 400,
    unit: Unit.g,
    notes: 'Ripe',
    aisle: Aisle.produce,
  );
  final salt = Ingredient(
    name: LocalText(en: 'Salt', nl: 'Zout'),
    freeText: LocalText(en: 'a pinch', nl: 'een snufje'),
    optional: true,
  );
  final step = RecipeStep(
    title: LocalText(en: 'Simmer'),
    instruction: LocalText(en: 'Simmer the tomatoes.', nl: 'Laat pruttelen.'),
    ingredientIds: [tomatoes.id],
    timerSeconds: 600,
  );
  return Recipe(
    originalLocale: 'en',
    title: LocalText(en: title, nl: titleNl),
    description: LocalText(en: 'Red and warm.'),
    category: Category.soup,
    cuisine: 'Dutch',
    servings: 2,
    prepMinutes: 10,
    cookMinutes: 20,
    difficulty: Difficulty.easy,
    sourceUrl: 'https://example.com/soup',
    createdAt: DateTime(2026, 5),
    updatedAt: DateTime(2026, 5),
    ingredients: [tomatoes, salt],
    prepItems: [PrepItem(text: LocalText(en: 'Take out a pan'))],
    steps: [
      step,
      RecipeStep(instruction: LocalText(en: 'Serve hot.')),
    ],
    media: [
      RecipeMedia(kind: MediaKind.photo, file: 'cover.jpg', isCover: true),
      RecipeMedia(
        kind: MediaKind.link,
        url: 'https://example.com/video',
        stepId: step.id,
      ),
    ],
  );
}

/// Scrolls to [finder] in the topmost list and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}
