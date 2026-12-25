# Recipe Flow

Your recipes. Your kitchen. Your flow.

A free, offline cookbook and cooking companion for Android, in English and Dutch. No account, no ads, no tracking. In development.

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
