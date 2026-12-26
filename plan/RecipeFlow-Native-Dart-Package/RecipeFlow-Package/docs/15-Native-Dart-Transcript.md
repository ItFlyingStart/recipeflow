# Native Dart YouTube transcript import

## Decision
Use a Dart-only client adapter, not Python, a hosted transcript service, or cloud AI. Candidate: https://pub.dev/packages/youtube_transcript_api (unofficial, unverified publisher; evaluate version 1.0.0). Alternative: https://pub.dev/packages/youtube_transcript_dart. Neither has been tested here. Review source, licence, dependencies, maintenance and real Android behavior before adoption. Package claims are not a guarantee.

## Important constraints
- Internet is required to fetch captions from YouTube. No third-party transcript service or cloud inference; local processing and storage only. Explain network request before user consent.
- YouTube's official captions.download requires permission to edit captions: https://developers.google.com/youtube/v3/docs/captions/download .
- Unofficial interfaces can change or be blocked. YouTube API Services policies restrict undocumented access and scraping for API clients: https://developers.google.com/youtube/terms/developer-policies . Review applicability and rights before enabling or distributing; do not assume public captions grant reuse rights. No bypass of access restrictions, bot protections or rate limits. If no permitted route is available, disable automatic retrieval and offer manual paste.
- Do not use the candidate library's advertised protection-bypass behavior; inspect its implementation before use. If it depends on bypassing protections, do not integrate it; retain manual import or use authorized caption files.
- No video/audio downloads, proxy rotation, account cookies, or silent cloud fallback. Private, restricted, unavailable or captionless videos may fail. Never promise universal support.

## User journey
Share a YouTube link to RecipeFlow or paste it. Validate URL; show source and consent for online caption retrieval. Select available language (prefer original, then EN/NL); distinguish auto-generated captions. Fetch once, show progress and cancel. Preview transcript, optionally edit; local AI extracts draft; review quantities, steps and unknowns; explicitly save. Preserve source URL and timestamps. If unavailable, offer paste transcript or import user-provided SRT/VTT, manual entry or cancel. Do not silently substitute another language.

## Data and privacy
Store transcript only with user consent; default discard after approved recipe save. Store source URL and segment timestamps if user chooses. No transcript content in logs. No network calls from local AI. Fetch only after explicit user action; no background polling. Respect source rights and applicable retention requirements. User-provided transcript may be incomplete; quantities shown on screen may be absent. Do not invent missing data.

## Acceptance
On Android, a permitted public caption source can produce timestamped segments, or a clear recoverable error. No-caption, blocked, offline, timeout, invalid URL and cancellation paths are tested. Local manual import and cooking work offline. A successful fetch does not imply recipe accuracy or permission to reuse.
