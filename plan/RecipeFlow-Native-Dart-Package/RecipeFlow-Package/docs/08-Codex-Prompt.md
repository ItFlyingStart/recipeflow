# Codex implementation prompt
Build RecipeFlow, an Android-first Flutter cooking assistant, using this package as the specification. Read all docs and sample data first. Work in a new Flutter project. Implement incrementally and run tests after each milestone.

Use Riverpod, go_router, Drift/SQLite, app-owned media storage and Flutter gen_l10n. Verify current compatible dependencies and platform requirements. No backend or account in MVP.

Deliver: bilingual EN/NL UI; recipe CRUD and drafts; searchable library; photo/video and external YouTube links; ingredient scaling; preparation checklist; guided steps; persistent cooking sessions and timers; shopping list; versioned backup/restore. Follow docs/03-UX-UI.md and designs/ for visual direction.

Use a feature-based structure with repository interfaces, migrations, safe media handling and transactional restore. Handle Android lifecycle and permission denial. Never download YouTube videos. Add unit, widget and integration tests. Use sample data as optional seed, not mandatory user content.

Start with a short implementation plan and project scaffold. Implement milestones in docs/06-Roadmap.md. Report test results and any limitations honestly. Do not mark unfinished features complete. Produce build instructions for an Android APK and release signing guidance without committing secrets.


## Additional mandatory local AI instructions
Read docs/11-Local-AI.md through docs/14-Local-AI-Tests.md. Implement strictly on-device inference only. First validate current official SDK capabilities and device support; do not assume Gemini Nano can fetch or analyze a YouTube URL. No cloud fallback, API keys, remote inference, scraping, video downloading or external transcript services. URL import saves attribution only; offer user-provided text, photos and authorized local video. Provide a capability screen and manual entry fallback. Build a review-before-save flow and tests. If an SDK capability is unavailable, expose a clear limitation rather than simulating success. Verify offline operation after model installation. Report real device test results separately from untested assumptions.


## Native Dart transcript import update
Read docs/15-Native-Dart-Transcript.md and docs/16-Transcript-Implementation.md. These supersede the earlier blanket prohibition on online transcript retrieval only for the optional, consented, permitted YouTube caption fetch. Keep all inference and storage local. Evaluate the Dart candidate before use; reject any dependency requiring protection bypass. Implement adapter only if permitted and viable; otherwise ship manual transcript/SRT/VTT import and report the limitation. No cloud AI, Python, proxies or video downloading. Include tests and honest device validation results.
