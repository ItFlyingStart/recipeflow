# Local AI acceptance tests

- Supported and unsupported Android devices: capability detection, missing model, user-declined provisioning, manual fallback.
- After model provisioning, airplane mode: text and supported image extraction, editing, saving, search, cooking and backup work without network.
- Inspect app network behavior: no recipe content or inference requests leave the device; distinguish external YouTube playback and OS model provisioning.
- URL-only import stores link, never claims video was analyzed; no automatic download or cloud fallback.
- EN/NL samples, mixed language, missing quantities, multiple recipes, contradictory instructions and malformed model output.
- Prompt injection in source treated as data; unknown food safety temperatures flagged for review, not invented.
- Cancel, low memory, long video, battery/thermal limits, app process death and temporary-file cleanup.
- User review required before database commit; failed import leaves existing recipes unchanged.
- Measure extraction accuracy against manually annotated examples and record device, model, SDK and limitations before enabling video import.
