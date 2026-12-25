import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:recipeflow/services/media_store.dart';

void main() {
  late Directory folder;
  late MediaStore store;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('recipeflow');
    store = MediaStore(Directory(p.join(folder.path, 'media')));
  });
  tearDown(() => folder.deleteSync(recursive: true));

  File source(String name, List<int> bytes) =>
      File(p.join(folder.path, name))..writeAsBytesSync(bytes);

  test('photos lose their location but stay upright', () async {
    final image = img.Image(width: 40, height: 20);
    image.exif.imageIfd.orientation = 6;
    image.exif.gpsIfd.setGpsLocation(latitude: 52.37, longitude: 4.89);
    final photo = source('photo.jpg', img.encodeJpg(image));
    expect(img.decodeJpgExif(photo.readAsBytesSync())!.gpsIfd.isEmpty, isFalse);
    final name = await store.addPhoto(photo);
    final exif = img.decodeJpgExif(store.file(name).readAsBytesSync())!;
    expect(exif.gpsIfd.isEmpty, isTrue);
    expect(exif.imageIfd.orientation, 6);
  });

  test('other image types are accepted, other files are not', () async {
    final png = img.encodePng(img.Image(width: 4, height: 4, numChannels: 4));
    expect(await store.addPhoto(source('a.png', png)), endsWith('.png'));
    await expectLater(
      store.addPhoto(source('b.jpg', Uint8List(100))),
      throwsException,
    );
    expect(store.directory.listSync(), hasLength(1));
  });

  test('videos are copied unchanged', () async {
    final bytes = List.generate(5000, (i) => i % 256);
    final name = await store.addVideo(source('Film.MP4', bytes));
    expect(name, endsWith('.mp4'));
    expect(store.file(name).readAsBytesSync(), bytes);
  });

  test('a file that cannot be read leaves nothing behind', () async {
    await expectLater(
      store.addVideo(File(p.join(folder.path, 'gone.mp4'))),
      throwsA(isA<FileSystemException>()),
    );
    expect(store.directory.listSync(), isEmpty);
  });

  test('cleans up what is not used', () async {
    final kept = await store.addVideo(source('a.mp4', [1]));
    await store.addVideo(source('b.mp4', [2]));
    await store.cleanUp({kept});
    expect(store.directory.listSync().map((f) => p.basename(f.path)), [kept]);
  });

  test('keeps everything while a damaged database exists', () async {
    await store.addVideo(source('a.mp4', [1]));
    source('recipes.db.damaged-20260101', [0]);
    await store.cleanUp({});
    expect(store.directory.listSync(), hasLength(1));
  });

  test('a name can never point outside the folder', () {
    expect(p.dirname(store.file('../../secret').path), store.directory.path);
  });
}
