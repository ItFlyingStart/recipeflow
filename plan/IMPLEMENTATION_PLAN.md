# Recipe Flow: implementation plan

Written 2026-12-25. Source: the specification in `plan/RecipeFlow-Package/`.

**Goal:** a free Android app in English and Dutch that works offline. You save recipes, cook them step by step with timers, make shopping lists, and back everything up.

**Approach:** a new Flutter project at the repo root, built in seven milestones. About ten building blocks come from the owner's earlier apps. The specification stays untouched as reference.

**Name:** the app is called **Recipe Flow**, with a space, everywhere a user sees it. `recipeflow` is only the technical name (repo, Dart package, file names). The specification's spelling "RecipeFlow" is outdated.

## Status

M1 to M6 are built. M7 is done as far as an emulator allows. Still open, on a real phone with a build signed with the owner's key:

- [ ] Take a photo and a video with the camera
- [ ] A timer with the screen off, with battery saver on, and after a restart of the phone
- [ ] Listen to the bell, and walk through the app with TalkBack
- [ ] Save a backup to Google Drive and restore it
- [ ] Import with the on-device AI, on a phone that has it (section 11)
- [ ] Import from a photo of a real cookbook page
- [ ] Scroll through a large library (1,000 recipes are only tested without a screen)

The empty screens and category pictures were made with ComfyUI instead of Blender, with one style for the whole set.

## 1. What I checked before starting

| Check | Result |
|---|---|
| Specification | Eight wireframes, ten documents and one sample recipe; no source code |
| Toolchain | Flutter 3.50.4, Dart 3.14.4; three emulators available |
| Packages | All packages in section 4 resolve together |
| Android build | A release APK of an empty app with these packages builds (17 MB, Android 7 or newer, target SDK 36). It needs compile SDK 37; with 36 the build fails. It requests no internet permission |
| Blender | 5.3.1 installed |
| ComfyUI | Installed with Krea 2 Turbo and BiRefNet, but not running during this check |
| ArtCraft | VectorCraft's command line works; PhotoCraft and FigCraft are installed |

## 2. Gaps in the specification, and how I fill them

| # | Gap | Decision |
|---|---|---|
| 1 | The sample recipe has a preparation checklist, but the data model has no table for it | Add `prep_items`. The preparation screen shows these plus one line per ingredient |
| 2 | `history` repeats what `sessions` already holds | Drop `history`; a completed session is the history |
| 3 | "Snapshot or revision" is left open for sessions | Store a snapshot of the recipe and the chosen portions, so editing a recipe never changes a session in progress |
| 4 | Shopping is grouped by category, but ingredients have none | Add `aisle` to ingredients. The app suggests one from a small English and Dutch word list; the user can change it |
| 5 | Autosave could damage a finished recipe halfway through an edit | Autosave to a separate working copy; the recipe changes only on Save. This also survives Android closing the app while the camera is open |
| 6 | A cooking timer can be minutes late without the exact-alarm permission | See "Timers" in section 4 |
| 7 | Terracotta `#C86A35` with white text has a contrast of 3.77:1; normal text needs 4.5:1. Sage `#72856A` on cream has 3.69:1 | Use `#984718` and `#55674E` for text and buttons (4.6:1 or better on white, cream and beige). The original colours stay for decoration |
| 8 | The sample recipe has no timer, although the wireframe shows one | Add a 10-minute timer to "Cook the pasta" |
| 9 | Merging a backup needs "explicit duplicate handling" | For recipes that exist on both sides: keep mine, use the backup's, or keep both. One choice for all, adjustable per recipe |
| 10 | Settings are split between two storage systems | Keep them all in the database; `shared_preferences` is not needed |

## 3. What can be reused

Code is copied and adapted, not shared through a common package: the apps are separate repositories and should stay independent.

| From | What | Used for | Changes needed |
|---|---|---|---|
| Wardrobe Atlas | `backup/backup_service.dart` | Backup and restore: size limits, checksums, path checks, one-transaction restore | **Large.** New data, merge option, Drift instead of sqflite. It unpacks each file in memory with a 32 MB limit, so videos must be streamed to disk instead |
| Wardrobe Atlas | `photo_store.dart`, `photo_picker.dart`, `photo_field.dart` | Photos: staging, GPS removal, clean-up, recovery after Android closes the app | Medium: add video and several media per recipe |
| Wardrobe Atlas | `search.dart` (word splitting, accents, matching) | Search in both languages | Small |
| Wardrobe Atlas | `confirm_discard.dart`, theme structure, release signing, Android backup rules | Editor, theme, release | Small |
| HumanLens | Router, bottom navigation, app root, settings with language and text size | App skeleton | Small: add a theme setting |
| Blunder Guard | Drift setup, migration tests, `open_database.dart` (sets a damaged database aside) | Database | Small |
| Blunder Guard | `async_view.dart`, `empty_state.dart`, accessibility test, CI workflow | Loading and error states, checks | Small |
| Cloudsit | `timer_engine.dart` (end time instead of counting ticks) | Timers | Medium: several timers, stored in the database |
| Cloudsit | A bell from `assets/sounds/` | Timer sound | Convert for Android notifications |
| Rememoir | `reminders.dart`, notification entries in the Android manifest | Timer notifications | Medium: one-off alarms, plugin version 23 instead of 22 |
| Rememoir | Cormorant Garamond and Inter fonts, with licences | Typography | None |
| Wardrobe Atlas, Rememoir | ComfyUI, Blender and WebP export scripts | Artwork | New prompts and sizes |

New work, with nothing to reuse: recipe editor, portion scaling, cooking mode, shopping list merging, video, and external links.

## 4. Technical design

### Packages

| Topic | Choice |
|---|---|
| UI | `material_ui`, `go_router` 18 |
| State | `flutter_riverpod` 3.5 |
| Database | `drift` 2.36 with `drift_flutter` |
| Media | `image_picker`, `image`, `video_player`, `path_provider` |
| Cooking | `wakelock_plus`, `flutter_local_notifications` 23, `timezone` |
| Links and sharing | `url_launcher`, `share_plus` |
| Backup | `archive`, `file_picker` |
| Small helpers | `uuid`, `path`, `clock`, `intl` |

Android: compile SDK 37 and core library desugaring, both required by the notification plugin. Minimum and target SDK follow Flutter's defaults.

### Code layout

```
lib/
  main.dart
  app/         app root, router, navigation shell, theme, shared widgets
  l10n/        app_en.arb, app_nl.arb
  domain/      recipe, scaling, quantity text, shopping merge, timer rules, search (plain Dart)
  data/        database, repositories, media store, backup
  services/    notifications, wake lock, links
  features/    home/ library/ recipe/ editor/ cooking/ shopping/ settings/
art/           artwork sources and scripts (not shipped)
assets/        finished WebP, fonts, sounds, sample recipes
```

`domain/` never imports Flutter, so its rules can be tested quickly. Anything that depends on time takes the current time as input.

### Data model

Based on `05-Data.md`, with the changes from section 2:

- **recipes, ingredients, steps, step_ingredients, media:** as specified, plus `aisle` on ingredients and `revision` on recipes
- **prep_items:** `id`, `recipe_id`, `position`, `text_en`, `text_nl`
- **recipe_drafts:** `id`, `recipe_id` (empty for a new recipe), `content` (JSON), `updated_at`
- **sessions:** as specified, plus `servings` and `snapshot` (JSON)
- **session_checks:** as specified
- **timers:** as specified, plus `notification_id`
- **shopping_lists, shopping_items:** as specified, plus `position` and `recipe_id` (where an item came from)
- **settings:** `key`, `value`

Version 2 of the database adds `creator`, `import_method` and `reviewed_at` to **recipes**.

Rules:

- UUIDs as keys, foreign keys on, migration tests from the first version.
- Quantities are stored exactly as entered. Rounding happens only on screen, where 0.5 shows as ½.
- Only one session is active at a time. Starting another asks whether to finish or stop the first.
- Deleting a recipe also deletes its cooking history and stops its timers. The confirmation says so.

### Portions and shopping list

- Amount × chosen portions ÷ original portions. Without a valid original number, scaling is switched off.
- Free text such as "a pinch" never changes.
- Items merge only when name and unit family match: g with kg, ml with l, tsp with tbsp. Grams and cups never merge.
- Changing or ticking an item by hand protects it from being overwritten when recipes are added later.

### Timers

- Each timer stores its end time, so closing the app or a late tick never makes it drift.
- **App open:** the app itself rings on time. This is the normal case, because the screen stays on while cooking.
- **App in the background:** a scheduled notification. The first time a timer starts, the app asks for notification permission and offers the "Alarms & reminders" permission for exact timing. Without it, the notification may be late, and the app says so.
- After a restart of the app or phone, running timers continue and expired ones are shown as overdue.

### Media

- Photos are resized to at most 1600 px and stripped of GPS data.
- Videos are copied as they are. They may contain a location, so the backup warning mentions it. Above 200 MB the app asks first.
- Links must be `https`. They open in YouTube or the browser. If that fails, the app shows a message and a copy button.
- New files stay temporary until Save. Unused files are cleaned up at start-up.

### Backup and restore

- **Export:** a consistent copy of the data and media in one ZIP, streamed to the place the user picks. Missing media are reported, not fatal.
- **Restore:** check everything first (version, sizes, checksums, paths, references), show what is inside, then replace or merge in one transaction. If anything fails, current data is unchanged.
- Running timers are not restored; active sessions come back as paused.
- The sample recipe uses the same recipe format as the backup, so there is only one importer to test.

### Privacy

No accounts, analytics or internet permission in the release build. Android cloud backup is off, because recipes and photos would otherwise leave the phone without being asked.

## 5. Design and artwork

**Direction:** a warm printed cookbook: cream pages, terracotta actions, serif headings, large food photos. The wireframes set the content of each screen, not the look.

- **Fonts:** Cormorant Garamond for headings and Inter for text. The specification suggests Playfair Display only as an example, and these two are already available with licences.
- **Dark theme:** warm charcoal, for cooking in the evening.
- **Cooking mode:** instruction text of at least 22 sp, buttons of at least 64 dp, usable with one wet hand.
- **Wide screens:** two columns in the library, and ingredients beside the instruction in cooking mode.

| Asset | Count | Tool |
|---|---|---|
| Covers for the sample recipes | 6 | ComfyUI, Krea 2 Turbo |
| Step pictures for the main sample recipe | 3 | ComfyUI, checked by eye for correct cooking |
| Empty screens: no recipes, no results, no shopping list, nothing cooking | 4 | ComfyUI, one shared 3D style |
| Default cover for recipes without a photo | 1 per category | ComfyUI, same style |
| App icon and splash: open cookbook with steam | 1 set | VectorCraft (SVG) |
| Store banner and framed screenshots, only if publishing | 1 + about 5 | FigCraft |

Prompts, seeds and scripts are kept in `art/` so each picture can be remade. All shipped artwork stays under 4 MB.

**Sample recipes:** tomato pasta from the specification plus five more, all bilingual. They are offered on the empty home screen and never added without asking.

## 6. Milestones

Each one ends with a clean `flutter analyze`, passing tests, a check on the emulator and a commit.

### M1: Foundation
Project, theme, both languages, navigation, database with migration tests, settings, CI.
**Done when:** the empty app runs in both languages and themes, and the choices survive a restart.

### M2: Recipes
Library with search, filters and sorting; details with portion scaling; editor with working copy, reordering and validation; duplicate, delete, favourite; sample recipes.
**Done when:** a title alone can be saved as a draft; "tomaat" and "tomato" find the same recipe; closing the app during an edit loses nothing; 1,000 recipes scroll smoothly.

### M3: Cooking
Preparation checklist, steps, saved progress, several timers, notifications, screen kept on, finish with rating and notes, history.
**Done when:** the app can be killed at step 2 and resumes there with the right time left; timers work with permission granted and denied; the screen may sleep again after leaving.

### M4: Media
Photos and videos for recipes and steps, links, missing-file states, clean-up.
**Done when:** a recipe with a photo and a video works in flight mode, and cancelling leaves no files behind.

### M5: Shopping and backup
Generated lists, manual items, sharing as text; export, replace and merge.
**Done when:** export, wipe and restore gives back identical data and media; damaged, oversized and malicious files change nothing; a 500 MB backup works without running out of memory.

### M6: Artwork
Three samples for approval first (one cover, one empty screen, the icon), then the rest. Needs only M1, so it can be done between other milestones.
**Done when:** everything is in the app, within the size limit, and looks right in both themes.

### M7: Release quality
200% text, screen reader, small and large screens, low storage, complete integration test, signed build, build instructions.
**Done when:** the release gate in `07-Tests.md` passes on a real phone.

**Order:** M1, M2, M3, M4, M5, M7, with M6 in between. After M3 the app is already useful for daily cooking.

## 7. Testing

- **Unit:** scaling, quantity text, merging, search, timers, backup validation, matching translation keys
- **Database:** real SQLite on the PC, including migrations and failed transactions
- **Widget:** each screen in both languages, light and dark, at 200% text; contrast and touch size
- **Emulator:** create, cook, kill, resume, shop, export, wipe, restore
- **By hand on a phone:** camera, video, timers with the screen off, battery saver, reboot, saving to Google Drive

## 8. Working agreements

- Commits use the account's GitHub noreply address. Commits, code and documents contain no personal details, local user paths or tool credits.
- Signing keys, passwords and `key.properties` are never committed.
- Package versions are locked in `pubspec.lock`.

## 9. Decisions for the owner

None of these block M1, except the first if real recipes are entered early.

| Decision | Default | Needed by |
|---|---|---|
| Application ID (permanent once published) | `com.itflyingstart.recipeflow` | First install with real recipes |
| Heading font | Cormorant Garamond, already available | M1, easy to change later |
| Artwork style | Realistic food photos, soft 3D for empty screens | M6 |
| Google Play or direct install | Built to Play standards, installed directly at first | M7 |

## 10. Main risks

| Risk | Response |
|---|---|
| Timers late on phones with strict battery saving | Ring in the app while it is open; test on a real phone in M3, not at the end |
| The editor grows complicated | Title first, everything else in collapsible sections; working copy and saving tested apart from the screen |
| Large videos make backups slow or fail | Stream everything; show size and progress; test with 500 MB in M5 |
| Generated food pictures show wrong cooking | Check each by eye; leave out a step picture rather than show a wrong one |

**Later, not in version 1:** importing recipes from websites, speech in videos (section 11), voice guidance, translation and sync.

## 11. Importing recipes

Added after version 1 was built, from the second specification (`RecipeFlow-Native-Dart-Package`, documents 11 to 16).

**What it does:** the user pastes a recipe or transcript, takes photos of a recipe, opens a subtitle file (SRT or VTT), or shares text or a link from another app. The app makes a first version, which opens in the editor with a list of what is still unknown and the original text next to it. Nothing is added to the recipes until the user saves.

| Question | Decision |
|---|---|
| Fetching subtitles from YouTube | **Not built.** The two libraries in the specification were checked. One poses as an Android client to get around YouTube's protection; the other takes captions out of the web page. YouTube's terms allow neither, and the official API gives captions only to the owner of a video. It would also need internet permission. Tried again without a library on 26 December 2026, on three public videos: the page lists the captions, but the files come back empty, so YouTube now guards them. For a YouTube link the app offers a question to share with an AI app that can watch videos, or the user pastes the transcript |
| Reading a text | Rules for English and Dutch: headings, amounts, numbered steps, times. This works on every phone |
| AI | Gemini Nano through ML Kit, only on phones that have it, and only after asking to download it. It sorts the text; the app itself reads the amounts and times. A number that is not in the source is dropped or reported. If the AI fails, the rules take over |
| AI in another app | The app makes a question from what the user describes, to copy or share to any AI app. The answer is JSON in a fixed form, which the app recognises when it is pasted or shared. Quotes and commas that got damaged are repaired; an incomplete answer is refused with an explanation. The user is told that an AI wrote it. The app itself still sends nothing |
| Photos | ML Kit text recognition, included in the app (this makes the download about 15 MB larger). It reads Latin script only |
| Internet permission | Still none. The ML Kit libraries ask for it to send statistics; the manifest removes it, and the check on GitHub guards that |
| Transcripts without AI | Divided into steps, each with a link to its moment in the video. Ingredients are not guessed |
| `import_jobs` table | Not needed: an import takes seconds, and its result is stored as a draft, which survives closing the app |
| Original text | Kept in memory only, until the app closes. The link, the maker, the way of importing and the date of approval are stored |
| Speech in local videos | Not built. The specification asks to evaluate this first; it needs a large speech model |

**Checked on an emulator, with a release build in flight mode:** a photo of a printed Dutch recipe, a subtitle file, and links shared with the app closed and open. **Not checked:** the on-device AI, which emulators do not have, and photos of real cookbook pages. The app's handling of the AI's answers is tested with a stand-in.
