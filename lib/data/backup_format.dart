import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;

import '../domain/app_settings.dart';
import '../domain/recipe.dart';
import '../domain/recipe_types.dart';
import '../domain/shopping.dart';

const backupVersion = 1;
const _format = 'recipe-flow';
const _mediaFolder = 'media/';
final _mediaName = RegExp(r'^[\w-]+\.\w{2,4}$');

/// The file is damaged or is not one of our backups.
class InvalidBackupException implements Exception {
  const InvalidBackupException(this.reason);

  /// For developers; the user sees a general message.
  final String reason;

  @override
  String toString() => 'InvalidBackupException: $reason';
}

/// The backup was made by a newer version of the app.
class NewerBackupException implements Exception {}

/// Upper bounds that keep a hostile file from filling memory or storage.
class BackupLimits {
  const BackupLimits({
    this.entries = 50000,
    this.dataBytes = 64 * 1024 * 1024,
    this.totalBytes = 16 * 1024 * 1024 * 1024,
  });

  final int entries;

  /// For each of the text files.
  final int dataBytes;
  final int totalBytes;
}

/// A cooking session as it is kept in a backup. Running timers are not.
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.recipe,
    required this.portions,
    required this.step,
    required this.status,
    required this.startedAt,
    required this.completedAt,
    required this.rating,
    required this.notes,
    required this.checked,
  });

  factory SessionRecord.fromJson(Map<String, Object?> json) {
    final step = json['step'] as int?;
    final rating = json['rating'] as int?;
    final recipe = Recipe.fromJson(json['recipe']! as Map<String, Object?>);
    if (step != null && (step < 0 || step >= recipe.steps.length) ||
        rating != null && (rating < 1 || rating > 5)) {
      throw const FormatException('Invalid session');
    }
    final completedAt = json['completedAt'] as String?;
    final status = SessionStatus.values.byName(json['status']! as String);
    if (status == SessionStatus.completed && completedAt == null) {
      throw const FormatException('Invalid session');
    }
    return SessionRecord(
      id: json['id']! as String,
      recipe: recipe,
      portions: (json['portions'] as num?)?.toDouble(),
      step: step,
      status: status,
      startedAt: DateTime.parse(json['startedAt']! as String).toLocal(),
      completedAt: completedAt == null
          ? null
          : DateTime.parse(completedAt).toLocal(),
      rating: rating,
      notes: json['notes'] as String?,
      checked: (json['checked']! as List).cast<String>().toSet(),
    );
  }

  final String id;

  /// As it was when cooking started.
  final Recipe recipe;
  final double? portions;
  final int? step;
  final SessionStatus status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int? rating;
  final String? notes;
  final Set<String> checked;

  Map<String, Object?> toJson() => {
    'id': id,
    'recipe': recipe.toJson(),
    'portions': ?portions,
    'step': ?step,
    'status': status.name,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'completedAt': ?completedAt?.toUtc().toIso8601String(),
    'rating': ?rating,
    'notes': ?notes,
    'checked': [...checked],
  };
}

/// Everything in a backup except the photos and videos themselves.
class BackupContents {
  const BackupContents({
    required this.createdAt,
    required this.recipes,
    required this.drafts,
    required this.sessions,
    required this.shopping,
    required this.settings,
    this.missingMedia = const {},
  });

  final DateTime createdAt;
  final List<Recipe> recipes;

  /// Unsaved edits, and whether each is of a new recipe.
  final List<({Recipe recipe, bool isNew})> drafts;
  final List<SessionRecord> sessions;
  final List<ShoppingItem> shopping;
  final AppSettings settings;

  /// Files that were already gone when the backup was made.
  final Set<String> missingMedia;

  Set<String> get media => {
    for (final recipe in [
      ...recipes,
      for (final d in drafts) d.recipe,
      for (final s in sessions)
        if (s.status == SessionStatus.active) s.recipe,
    ])
      for (final m in recipe.media) ?m.file,
  };
}

/// Writes [contents] and the files in [media], by name, to [target]. Never
/// holds a whole photo or video in memory.
Future<void> writeBackup(
  String target,
  BackupContents contents,
  Map<String, String> media,
) async {
  final zip = ZipFileEncoder()..create(target);
  void add(String name, Object? json) =>
      zip.addArchiveFile(ArchiveFile.string('$name.json', jsonEncode(json)));
  try {
    add('manifest', {
      'format': _format,
      'version': backupVersion,
      'createdAt': contents.createdAt.toUtc().toIso8601String(),
      'missingMedia': [...contents.missingMedia],
    });
    add('recipes', [for (final r in contents.recipes) r.toJson()]);
    add('drafts', [
      for (final d in contents.drafts)
        {'isNew': d.isNew, 'recipe': d.recipe.toJson()},
    ]);
    add('sessions', [for (final s in contents.sessions) s.toJson()]);
    add('shopping', [for (final i in contents.shopping) i.toJson()]);
    add('settings', {
      'language': contents.settings.languageCode,
      'theme': contents.settings.theme.name,
      'textSize': contents.settings.textSize.name,
    });
    for (final MapEntry(key: name, value: path) in media.entries) {
      // Photos and videos are compressed already.
      await zip.addFile(File(path), '$_mediaFolder$name', ZipFileEncoder.store);
    }
  } finally {
    await zip.close();
  }
}

/// Checks the backup in [zipPath] completely and unpacks its photos and videos
/// in [folder].
BackupContents readBackup(String zipPath, String folder, BackupLimits limits) {
  final input = InputFileStream(zipPath);
  try {
    // Unpacking stops at the size and compares the checksum that the archive
    // states for each file.
    final archive = ZipDecoder().decodeStream(input, verify: true);
    if (archive.length > limits.entries) {
      throw const InvalidBackupException('too many files');
    }
    var total = 0;
    for (final file in archive) {
      total += file.size;
      if (file.size < 0 || total > limits.totalBytes) {
        throw const InvalidBackupException('too large');
      }
    }

    Object? json(String name) {
      final file = archive.find('$name.json');
      if (file == null) throw InvalidBackupException('no $name');
      if (file.size > limits.dataBytes) {
        throw InvalidBackupException('$name too large');
      }
      final output = OutputMemoryStream();
      file.decompress(output);
      if (output.length != file.size) {
        throw InvalidBackupException('$name damaged');
      }
      return jsonDecode(utf8.decode(output.getBytes()));
    }

    final contents = _parse(json);
    for (final name in contents.media) {
      if (!_mediaName.hasMatch(name)) {
        throw const InvalidBackupException('bad media name');
      }
      final file = archive.find('$_mediaFolder$name');
      if (file == null) {
        if (contents.missingMedia.contains(name)) continue;
        throw const InvalidBackupException('media missing');
      }
      final output = OutputFileStream(p.join(folder, name));
      try {
        file.decompress(output);
      } finally {
        output.closeSync();
      }
      if (output.length != file.size) {
        throw const InvalidBackupException('media damaged');
      }
    }
    return contents;
  } on InvalidBackupException {
    rethrow;
  } on NewerBackupException {
    rethrow;
  } on FileSystemException {
    rethrow; // For example a full phone, which is not the backup's fault.
  } catch (e) {
    // Wrong types and unknown values end up here.
    throw InvalidBackupException('$e');
  } finally {
    input.closeSync();
  }
}

BackupContents _parse(Object? Function(String name) json) {
  final manifest = json('manifest')! as Map<String, Object?>;
  if (manifest['format'] != _format) {
    throw const InvalidBackupException('not a Recipe Flow backup');
  }
  if (manifest['version']! as int > backupVersion) throw NewerBackupException();

  List<T> all<T>(String name, T Function(Map<String, Object?>) parse) => [
    for (final item in json(name)! as List) parse(item as Map<String, Object?>),
  ];

  final recipes = all('recipes', Recipe.fromJson);
  final settings = json('settings')! as Map<String, Object?>;
  final language = settings['language'] as String?;
  final contents = BackupContents(
    createdAt: DateTime.parse(manifest['createdAt']! as String).toLocal(),
    missingMedia: (manifest['missingMedia']! as List).cast<String>().toSet(),
    recipes: recipes,
    drafts: all(
      'drafts',
      (d) => (
        isNew: d['isNew']! as bool,
        recipe: Recipe.fromJson(d['recipe']! as Map<String, Object?>),
      ),
    ),
    sessions: all('sessions', SessionRecord.fromJson),
    shopping: all('shopping', ShoppingItem.fromJson),
    settings: AppSettings(
      languageCode: AppSettings.languageCodes.contains(language)
          ? language
          : null,
      theme: ThemeChoice.values.byName(settings['theme']! as String),
      textSize: TextSize.values.byName(settings['textSize']! as String),
    ),
  );

  final ids = {for (final r in recipes) r.id};
  void unique(Iterable<String> values) {
    final seen = <String>{};
    if (!values.every(seen.add)) {
      throw const InvalidBackupException('duplicate id');
    }
  }

  unique(recipes.map((r) => r.id));
  unique(recipes.expand((r) => r.ingredients.map((i) => i.id)));
  unique(recipes.expand((r) => r.prepItems.map((i) => i.id)));
  unique(recipes.expand((r) => r.steps.map((s) => s.id)));
  unique(recipes.expand((r) => r.media.map((m) => m.id)));
  unique(contents.sessions.map((s) => s.id));
  unique(contents.shopping.map((i) => i.id));
  unique(contents.drafts.map((d) => d.recipe.id));
  if (contents.sessions.any((s) => !ids.contains(s.recipe.id)) ||
      contents.drafts.any((d) => !d.isNew && !ids.contains(d.recipe.id))) {
    throw const InvalidBackupException('unknown recipe');
  }
  if (contents.sessions.where((s) => s.status == SessionStatus.active).length >
      1) {
    throw const InvalidBackupException('several active sessions');
  }
  return contents;
}
