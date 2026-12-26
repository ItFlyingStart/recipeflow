# Roadmap
1. Foundation: Flutter scaffold, theme, routing, localization, database migrations.
2. Library: CRUD, draft editor, search, filters, favourites.
3. Cooking: checklist, step navigation, session persistence, timers.
4. Media: local photos/video, external links, cleanup and missing media.
5. Shopping and backup: scaling, shopping list, ZIP export/restore.
6. Polish: accessibility, Android lifecycle, tests, performance, signed release.

## Later
Website recipe import using structured Recipe data, OCR, voice guidance, translation and optional sync. Review imported content before saving. External services require explicit consent and privacy review.

## Estimate
Indicative only: 5–8 weeks part-time for MVP, dependent on experience, testing and polish. Re-estimate after foundation.


## Local AI milestones
1. Device capability probe and local-only proof of concept on real Android hardware.
2. Text and photo extraction, structured draft and review.
3. Evaluate local speech transcription and sampled-frame OCR for authorized local videos; test memory, battery and quality before enabling.
4. Android share URL as source-only, with clear instructions for transcript or local media.
5. Regression tests and airplane-mode verification after model provisioning. Estimates depend on device and model; do not promise full YouTube URL extraction.


## Transcript import milestone
First validate policy and dependency suitability; then prototype on authorized videos, add consent and error states, manual fallback, local extraction and review. Release only after real-device testing. No guaranteed automatic import.
