import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipeflow/app/providers.dart';
import 'package:recipeflow/data/recipe_repository.dart';
import 'package:recipeflow/domain/recipe_types.dart';
import 'package:recipeflow/features/import/import_screen.dart';
import 'package:recipeflow/services/import_device.dart';

import '../support.dart';

const _pasta = '''
Tomato pasta
Ingredients
200 g pasta
tomatoes
Method
1. Boil the pasta for 10 minutes.
2. Add the tomatoes.
''';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _open(WidgetTester tester) async {
  await tapOn(tester, find.text('Add recipe'));
  await tapOn(tester, find.text('Import from text, photo or subtitles'));
}

Future<void> _continue(WidgetTester tester) async {
  // Typing scrolls to the cursor in the next frame.
  await tester.pumpAndSettle();
  await tapOn(tester, find.text('Continue and check'));
}

void main() {
  testWidgets('a pasted recipe is checked before it is saved', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await _open(tester);
    await tester.enterText(_field('Recipe or transcript'), _pasta);
    await tester.enterText(
      _field('Web address of the source'),
      'https://example.com/pasta',
    );
    await tester.enterText(_field('Made by (optional)'), 'Robin');
    await _continue(tester);

    expect(find.text('Check the imported recipe'), findsOneWidget);
    expect(find.text('Number of portions unknown'), findsOneWidget);
    expect(find.text('Amount unknown: tomatoes'), findsOneWidget);
    expect(await db.select(db.recipes).get(), isEmpty);
    await tapOn(tester, find.text('Show the original text'));
    expect(find.textContaining('200 g pasta'), findsOneWidget);
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_field('Portions'));
    await tester.enterText(_field('Portions'), '2');
    await tester.pumpAndSettle();
    expect(find.text('Number of portions unknown'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final row = await db.select(db.recipes).getSingle();
    final recipe = (await RecipeRepository(db).load(row.id))!;
    expect(recipe.importMethod, ImportMethod.text);
    expect(recipe.needsReview, isFalse);
    expect(recipe.creator, 'Robin');
    expect(recipe.sourceUrl, 'https://example.com/pasta');
    expect(recipe.steps.first.timerSeconds, 600);
    expect(find.text('Robin'), findsOneWidget);
  });

  testWidgets('a shared YouTube link is only saved', (tester) async {
    final db = memoryDatabase();
    await pumpApp(
      tester,
      db,
      importDevice: FakeImportDevice(
        shared: 'https://youtu.be/dQw4w9WgXcQ?si=tracking',
      ),
    );
    expect(find.byType(ImportScreen), findsOneWidget);
    expect(find.text('Ask an AI about this video'), findsOneWidget);
    await _continue(tester);
    expect(find.text('No steps found'), findsOneWidget);
    await tester.enterText(_field('Title'), 'From the video');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final recipe = await db.select(db.recipes).getSingle();
    expect(recipe.sourceUrl, 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
    expect(recipe.importMethod, ImportMethod.link);
    expect(recipe.status, RecipeStatus.draft);
  });

  testWidgets('asks an AI in another app about a video', (tester) async {
    final db = memoryDatabase();
    final device = FakeImportDevice(shared: 'https://youtu.be/dQw4w9WgXcQ');
    String? question;
    await pumpApp(
      tester,
      db,
      importDevice: device,
      overrides: [
        shareTextProvider.overrideWithValue((text) async => question = text),
      ],
    );
    await tapOn(tester, find.text('Ask an AI about this video'));
    expect(question, contains('watch?v=dQw4w9WgXcQ'));

    // The answer comes back in a new screen, without the link filled in.
    device.share!(
      '{"recipes":[{"sourceUrl":"https://www.youtube.com/watch?v=dQw4w9WgXcQ",'
      '"creator":"Kitchen","title":"Eggs","ingredients":["2 eggs"],'
      '"steps":["Fry the eggs."]}]}',
    );
    await tester.pumpAndSettle();
    await _continue(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final recipe = await db.select(db.recipes).getSingle();
    expect(recipe.sourceUrl, 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
    expect(recipe.creator, 'Kitchen');
  });

  testWidgets('text shared while the app is open', (tester) async {
    final device = FakeImportDevice();
    await pumpApp(tester, memoryDatabase(), importDevice: device);
    device.share!(_pasta);
    await tester.pumpAndSettle();
    expect(find.textContaining('200 g pasta'), findsOneWidget);
    // Twice the same is no problem.
    device.share!(_pasta);
    await tester.pumpAndSettle();
    expect(find.byType(ImportScreen), findsOneWidget);
  });

  testWidgets('photos add up to one recipe', (tester) async {
    final db = memoryDatabase();
    final device = FakeImportDevice();
    final picker = FakeMediaPicker()..next = File('page.jpg');
    await pumpApp(tester, db, importDevice: device, mediaPicker: picker);
    await _open(tester);
    await tapOn(tester, find.text('Choose a photo'));
    expect(find.textContaining('No text was found'), findsOneWidget);
    device.photoText = 'Soup\nIngredients\n1 onion';
    await tapOn(tester, find.text('Choose a photo'));
    device.photoText = 'Method\nChop the onion.';
    await tapOn(tester, find.text('Choose a photo'));
    await _continue(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final recipe = await db.select(db.recipes).getSingle();
    expect(recipe.importMethod, ImportMethod.photo);
    expect(await db.select(db.steps).get(), hasLength(1));
  });

  testWidgets('subtitles become steps with links into the video', (
    tester,
  ) async {
    final db = memoryDatabase();
    final device = FakeImportDevice()
      ..fileText =
          '1\n00:01:05,000 --> 00:01:09,000\nNow chop the onion.\n\n'
          '2\n00:01:10,000 --> 00:01:12,000\nAnd fry it.\n';
    await pumpApp(tester, db, importDevice: device);
    await _open(tester);
    await tapOn(tester, find.text('Choose subtitles'));
    await tester.enterText(
      _field('Web address of the source'),
      'https://youtu.be/dQw4w9WgXcQ',
    );
    await _continue(tester);
    await tester.enterText(_field('Title'), 'Onion');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final step = await db.select(db.steps).getSingle();
    expect(step.instructionEn, 'Now chop the onion. And fry it.');
    final link = await db.select(db.media).getSingle();
    expect(link.stepId, step.id);
    expect(link.url, 'https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=65s');
  });

  testWidgets('chooses between several recipes', (tester) async {
    await pumpApp(tester, memoryDatabase());
    await _open(tester);
    await tester.enterText(
      _field('Recipe or transcript'),
      '$_pasta\nFried egg\nIngredients\n2 eggs\nMethod\nFry the eggs.',
    );
    await _continue(tester);
    expect(find.text('Which recipe?'), findsOneWidget);
    await tester.tap(find.text('Fried egg'));
    await tester.pumpAndSettle();
    expect(find.text('Check the imported recipe'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('Title')).initialValue,
      'Fried egg',
    );
  });

  testWidgets('leaving asks first, and keeps nothing', (tester) async {
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await _open(tester);
    await tester.enterText(_field('Recipe or transcript'), _pasta);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(ImportScreen), findsNothing);
    expect(await db.select(db.recipeDrafts).get(), isEmpty);
  });

  testWidgets('a question for an AI in another app, and its answer', (
    tester,
  ) async {
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return call.method == 'Clipboard.getData' && clipboard != null
            ? {'text': clipboard}
            : null;
      },
    );
    final db = memoryDatabase();
    await pumpApp(tester, db);
    await _open(tester);
    await tapOn(tester, find.text('Paste'));
    expect(find.text('There is no copied text to paste.'), findsOneWidget);

    await tapOn(tester, find.text('Ask an AI for a recipe'));
    await tapOn(tester, find.text('Copy question'));
    expect(find.text('Describe the recipe first.'), findsOneWidget);
    await tester.enterText(_field('What do you want to cook?'), 'Fried eggs');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Copy question'));
    expect(clipboard, contains('Fried eggs'));
    expect(find.textContaining('Copied. Paste it'), findsOneWidget);

    clipboard = '```json\n{"recipes":[{"title":"Fried eggs","servings":1,';
    await tapOn(tester, find.text('Paste'));
    await _continue(tester);
    expect(find.textContaining('This answer is not complete'), findsOneWidget);

    clipboard =
        '```json\n{"recipes":[{"title":"Fried eggs","servings":1,'
        '"ingredients":["2 eggs"],"steps":["Fry the eggs for 3 minutes."]}]}\n'
        '```';
    await tapOn(tester, find.text('Paste'));
    await _continue(tester);
    expect(find.textContaining('An AI wrote this recipe'), findsOneWidget);
    expect(find.text('Show the original text'), findsNothing);
    expect(await db.select(db.recipes).get(), isEmpty);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final recipe = await db.select(db.recipes).getSingle();
    expect(recipe.titleEn, 'Fried eggs');
    expect(recipe.importMethod, ImportMethod.chatAi);
  });

  group('AI on the phone', () {
    FakeImportDevice ready(Future<String> Function(String) answer) =>
        FakeImportDevice(status: AiStatus.available)..answer = answer;

    Future<void> ask(WidgetTester tester, FakeImportDevice device) async {
      await pumpApp(tester, memoryDatabase(), importDevice: device);
      await _open(tester);
      await tester.enterText(
        _field('Recipe or transcript'),
        'Boil 200 g pasta for ten minutes and eat it.',
      );
      await tester.ensureVisible(find.text('Continue and check'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue and check'));
    }

    testWidgets('sorts the text, and invented numbers are reported', (
      tester,
    ) async {
      await ask(
        tester,
        ready((prompt) async {
          expect(prompt, contains('Boil 200 g pasta'));
          return '{"recipes":[{"title":"Pasta","servings":4,'
              '"ingredients":["200 g pasta"],'
              '"steps":["Boil the pasta for 10 minutes.","Bake at 180 °C."]}]}';
        }),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(_field('Title')).initialValue,
        'Pasta',
      );
      expect(find.text('Number of portions unknown'), findsOneWidget);
      expect(find.textContaining('not in the text: 2'), findsOneWidget);
    });

    testWidgets('falls back when it fails', (tester) async {
      await ask(tester, ready((_) async => 'I cannot help with that.'));
      await tester.pumpAndSettle();
      expect(find.textContaining('The AI could not read this'), findsOneWidget);
      expect(find.text('Check the imported recipe'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await ask(
        tester,
        ready((_) async => throw PlatformException(code: 'failed')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Check the imported recipe'), findsOneWidget);
    });

    testWidgets('can be cancelled', (tester) async {
      final answer = Completer<String>();
      final device = ready((_) => answer.future);
      await ask(tester, device);
      await tester.pump();
      expect(find.textContaining('This can take a minute'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(device.cancelled, isTrue);
      answer.complete('{"recipes":[{"steps":["Late"]}]}');
      await tester.pumpAndSettle();
      expect(find.text('Check the imported recipe'), findsNothing);
      expect(find.textContaining('Boil 200 g pasta'), findsOneWidget);
    });

    testWidgets('is downloaded only after asking', (tester) async {
      final device = FakeImportDevice(status: AiStatus.downloadable);
      await pumpApp(tester, memoryDatabase(), importDevice: device);
      await _open(tester);
      await tapOn(tester, find.text('Download'));
      expect(find.text('Download the AI model?'), findsOneWidget);
      expect(device.status, AiStatus.downloadable);
      await tester.tap(find.text('Download').last);
      await tester.pumpAndSettle();
      expect(find.text('Use the AI on this phone'), findsOneWidget);
    });
  });
}
