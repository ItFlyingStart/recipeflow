# Technical architecture
## Approach
Flutter/Dart, Android first, local-first. Presentation -> application use cases -> repositories -> Drift/SQLite and app-owned files. No server in MVP.

## Proposed packages
Riverpod (state), go_router (navigation), Drift (database), path_provider (files), image_picker (media selection), video_player (local video), wakelock_plus (screen awake), flutter_local_notifications (notifications), Flutter gen_l10n (UI translation), shared_preferences (small settings). Verify current package versions, Android permissions and compatibility before pinning.

## Boundaries
RecipeRepository: CRUD, search, favourites. CookingSessionRepository: session state and step progress. MediaRepository: import, resolve and remove files. ShoppingRepository: lists and items. BackupService: versioned export/validated import. TimerService: timestamps, scheduling, reconciliation.

## Storage
Use UUIDs, foreign keys, transactions and migrations. Store relative media paths, not temporary picker paths. Copy media before committing references; clean orphan files after failed operations. Handle Android process death and picker recovery. Do not store video blobs in SQLite.

## Security and privacy
No analytics or account by default. Validate external URLs and archive entries; reject path traversal and excessive archive sizes. Avoid logging personal recipe content. Request only necessary permissions. Backups contain personal data; warn before sharing.

## Background behavior
Persist timers as timestamps; use supported notification scheduling with permission, and reconcile after resume/reboot as supported. Test battery restrictions and permission denial on real Android devices. Wake lock only while cooking.

## References
https://docs.flutter.dev/
https://riverpod.dev/
https://drift.simonbinder.eu/
https://docs.flutter.dev/ui/internationalization
https://pub.dev/packages/go_router


## Local AI extension
Flutter import UI -> ImportCoordinator -> local OCR / local transcription -> LocalRecipeExtractor interface -> validation -> editable review -> repository. Implement a Kotlin platform bridge to ML Kit GenAI Prompt API / AICore on supported devices; check availability and model readiness at runtime. Use structured output where supported. No remote AI provider, backend or API keys. See docs/11-Local-AI.md for input limitations and model provisioning.


## Transcript adapter
Import UI -> TranscriptRepository -> reviewed Dart adapter (optional network) -> local extraction -> review -> Drift. ManualTranscriptImporter is offline. The network boundary is limited to user-approved caption retrieval; no remote AI or third-party transcript service. See docs/15–16.
