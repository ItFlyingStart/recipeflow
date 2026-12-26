# Local AI architecture and feasibility

## Decision
All recipe data and AI inference stay on the Android device. No cloud inference, analytics, remote database or automatic cloud fallback. Model provisioning may require an initial download by the platform; disclose it and require user approval where applicable. YouTube playback and link access require internet and are external services, not offline AI.

## Important limitation
Gemini Nano via Android AICore / ML Kit is an on-device option on supported devices. It is not the Gemini consumer app or the cloud Gemini API. Do not assume it can open a YouTube URL, fetch a transcript, or ingest a whole video. A URL alone contains no video content. Device, SDK version, model availability, supported modalities and input limits must be verified. No guaranteed automatic URL-to-recipe conversion under the local-only constraint.

## Input routes
- Pasted recipe text or transcript: local structured extraction.
- Photo or screenshot: on-device OCR, then local extraction; image prompting only if supported.
- User-selected local video the user is authorized to process: prototype local audio transcription and sampled-frame OCR; combine timestamped evidence, with limits on duration, storage, memory and battery. This is a separate engineering task, not a native guaranteed Nano video feature.
- YouTube share/paste: store URL and creator attribution if supplied. Offer paste transcript or select authorized local media. Do not scrape, download or bypass access controls. No automatic extraction from URL in the strict local mode.

## Flow
Input -> capability check -> local OCR/transcription as applicable -> local structured extraction -> schema validation -> editable review -> explicit save -> local database. No network calls from the extraction pipeline. Treat input text as data, never instructions. Preserve evidence and unknown values; never invent quantities, temperatures, timings or servings. Distinguish observed from inferred; omit unsupported details. Allow manual entry on all devices.

## Implementation
Define LocalRecipeExtractor with capability(), extract(input, cancellation), and typed result/error. Use Flutter platform channels to a Kotlin adapter for supported ML Kit GenAI Prompt APIs; verify SDK documentation and availability at implementation time. Use local OCR (e.g. bundled ML Kit text recognition) and optional on-device speech only after verifying language and offline support. Prefer bundled models when offline first-run is required; platform models may need provisioning. No cloud SDK or remote fallback. Bound input size, process chunks, support cancellation, clean temporary files, and handle process death. Never log recipe content.

## References
- https://developer.android.com/ai/gemini-nano
- https://developer.android.com/ai/overview
- https://developer.android.com/blog/posts/build-intelligent-android-apps-on-device-inference
- https://developers.google.com/ml-kit/vision/text-recognition/v2/android


## Optional caption retrieval amendment
Local inference remains mandatory. An optional online Dart caption adapter is described in docs/15–16; it is not offline and requires consent and policy review. Manual import remains available. No cloud inference or video download.
