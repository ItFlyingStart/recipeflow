# Codex implementation prompt
Build RecipeFlow, an Android-first Flutter cooking assistant, using this package as the specification. Read all docs and sample data first. Work in a new Flutter project. Implement incrementally and run tests after each milestone.

Use Riverpod, go_router, Drift/SQLite, app-owned media storage and Flutter gen_l10n. Verify current compatible dependencies and platform requirements. No backend or account in MVP.

Deliver: bilingual EN/NL UI; recipe CRUD and drafts; searchable library; photo/video and external YouTube links; ingredient scaling; preparation checklist; guided steps; persistent cooking sessions and timers; shopping list; versioned backup/restore. Follow docs/03-UX-UI.md and designs/ for visual direction.

Use a feature-based structure with repository interfaces, migrations, safe media handling and transactional restore. Handle Android lifecycle and permission denial. Never download YouTube videos. Add unit, widget and integration tests. Use sample data as optional seed, not mandatory user content.

Start with a short implementation plan and project scaffold. Implement milestones in docs/06-Roadmap.md. Report test results and any limitations honestly. Do not mark unfinished features complete. Produce build instructions for an Android APK and release signing guidance without committing secrets.
