# RecipeFlow
Your recipes. Your kitchen. Your flow.

Android-first, offline-first Flutter cooking assistant. English and Dutch.

## Package contents
- docs/: product, requirements, UX, architecture, data, roadmap, tests, implementation prompt, localization and asset prompts.
- designs/: original low-fidelity SVG screen wireframes (not production artwork).
- sample-recipes/: bilingual example data and import format.

## Getting started
1. Read docs/01-Product.md and docs/02-Requirements.md.
2. Use docs/08-Codex-Prompt.md with Codex in a new project directory.
3. Implement and test in milestones. No Flutter source application is included; this is a design and implementation specification package.
4. Review the screen wireframes and create final artwork using the asset prompts.

RecipeFlow is a working brand selected by the user; availability has not been independently verified. No backend or account is required for MVP.


## Local AI edition
Read docs/11-Local-AI.md through docs/14-Local-AI-Tests.md before implementation. This edition prohibits cloud inference, cloud storage, analytics and automatic cloud fallback. YouTube itself is online; a URL alone is not a local video. Import user-provided text, images or authorized local video instead. No Flutter application is included; this is a specification package.


## Native Dart transcript import edition
Read docs/15-Native-Dart-Transcript.md and docs/16-Transcript-Implementation.md before implementation. This edition adds an optional online transcript retrieval adapter; AI inference and recipe storage remain on-device. No backend, paid service or API key. Network access to YouTube is not offline. Earlier statements prohibiting all network retrieval apply to the strict offline mode; this optional adapter requires explicit consent and a policy review. Specifications only, not a built or tested app.
