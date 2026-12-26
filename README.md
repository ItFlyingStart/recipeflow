# Recipe Flow

Your recipes. Your kitchen. Your flow.

A free, offline cookbook and cooking companion for Android, in English and Dutch. No account, no ads, no tracking.

- Recipes with photos, videos and links, for any number of portions
- Step-by-step cooking with several timers, which also ring when the app is closed
- Importing a recipe from text, photos or subtitles, read on the phone itself
- A ready-made question for any AI app, whose answer you can paste back as a recipe
- A shopping list that adds up the ingredients of several recipes
- Backups in one file, which you keep wherever you like

The app cannot use the internet: it does not ask for that permission. Links open in your browser. On phones that have one, Android's own AI model can help to sort an imported text; Android downloads it, and only when you ask for it.

The plan is in [plan/IMPLEMENTATION_PLAN.md](plan/IMPLEMENTATION_PLAN.md).

## Develop

You need Flutter 3.50.4 or newer and the Android SDK.

```
flutter pub get
flutter run
```

After changing texts in `lib/l10n/*.arb`:

```
flutter gen-l10n
```

After changing database tables:

```
dart run build_runner build
dart run drift_dev make-migrations
```

## Check

```
flutter analyze
flutter test
```

With a phone or emulator connected, this runs the whole app once, in a folder of its own:

```
flutter test integration_test
```

## Release

Android accepts updates only when they are signed with the same key, so make one once and keep it safe, together with its password:

```
keytool -genkeypair -v -keystore recipe-flow.jks -alias recipe-flow -keyalg RSA -keysize 4096 -validity 10000
```

Then create `android/key.properties`. Git ignores this file and the key:

```
storeFile=C:/path/to/recipe-flow.jks
storePassword=...
keyAlias=recipe-flow
keyPassword=...
```

Raise `version` in `pubspec.yaml` and build:

```
flutter build apk --release --split-per-abi
```

Without `key.properties` the build is signed with a debug key, which is only fit for testing.

## Artwork

Everything in `assets/scenes`, `assets/categories` and `assets/samples` and the app icon is made with the scripts in `art/`:

```
python art/generate.py     # needs ComfyUI with Krea 2 Turbo on this computer
python art/export.py
python art/icon.py         # needs VectorCraft
```
