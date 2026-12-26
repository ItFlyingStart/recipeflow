# Implementation guide: Dart transcript adapter

## Boundary
Define TranscriptRepository with listTracks(videoId), fetch(videoId, trackId, cancellation); return typed TranscriptSegment(startMs, durationMs, text), language, generated flag, source URL. Use separate ManualTranscriptImporter and LocalRecipeExtractor. UI depends only on interfaces; do not expose package types to UI or database.

## Spike before integration
1. Review candidate source and licence; check current YouTube terms and permissions. Do not implement protection bypasses. If not acceptable, stop automatic adapter and use manual import.
2. Evaluate https://pub.dev/packages/youtube_transcript_api on a real Android device with authorized test videos. Its README advertises unofficial internal access and protection bypass: do not enable or rely on that behavior. If the library cannot work without it, reject it. Alternative https://pub.dev/packages/youtube_transcript_dart requires the same review.
3. Verify current API signatures, language listing, timestamps, disposal, cancellation and timeouts. Pin reviewed version and lockfile only after testing. No claim of working integration until tested.
4. Implement a narrow adapter only for permitted retrieval. No credentials, proxies, cookies or automated retry on blocking. Use bounded timeout, explicit cancellation and user-triggered retry. Close HTTP clients. Android INTERNET permission only if online feature enabled in build; explain it in UI.
5. Parse only youtube.com/watch?v=, youtu.be, youtube.com/shorts/ and /live/ with exact host allowlist, HTTPS, valid 11-character video ID; reject arbitrary URLs, userinfo, malformed IDs and deceptive hosts. Canonicalize to watch URL; never fetch arbitrary pasted URLs. Test URL parsing separately.
6. Normalize captions to plain text, decode entities, preserve timestamps and language; cap response size and duration, handle malformed segments. Treat transcript as untrusted data, not AI instructions. Map errors to invalid link, no captions, unavailable, blocked, offline, timeout, cancelled, unexpected.
7. Integrate with local AI review flow. No auto-save, no fabricated quantities, temperatures, times or servings. Mark unknown values; link steps to timestamps only when supported by evidence.

## Tests
Unit: URL variants and spoofed hosts, segment parsing, language preference, empty/malformed data, error mapping, cancellation and limits. Widget: consent, loading, review, fallback, EN/NL, accessibility. Integration: authorized test fixtures, airplane mode, process death, denied consent, blocked access, no captions. Use mocked network in CI; live tests opt-in and never bypass restrictions.

## UI strings
EN: Import from YouTube / Fetch captions online / Paste transcript / No captions available / Review recipe / Internet required.
NL: Importeren van YouTube / Ondertiteling online ophalen / Transcript plakken / Geen ondertiteling beschikbaar / Recept controleren / Internet vereist.

## Delivery gate
Document tested devices, package version, permissions, policy review and failure cases. Keep automatic retrieval disabled if compliance or reliability is unresolved. Manual import must always work.
