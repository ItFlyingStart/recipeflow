# Functional requirements
## Recipe library
Create, edit, duplicate, delete with confirmation, favourite and search recipes. Filter by category, cuisine, time and difficulty. Search both language fields. Sort by name, recently added or last cooked.

## Recipe editor
Title required for draft; cover, description, category, cuisine, servings, prep/cook time, difficulty and source URL optional. Add ingredients with quantity, unit, optional flag and notes; support free-text quantities. Reorder ingredients and steps. Each step has title, instruction, related ingredients, media and optional timer. Validate before starting cooking; drafts remain editable.

## Guided cooking
Show preparation checklist, then one step at a time with previous/next, step count, related ingredients and media. Checklists are session-specific. Save progress and resume after restart. Allow skipping checklist items. Keep screen awake during active cooking only. Completion records date and optional notes/rating.

## Timers
Start, pause, resume, cancel and label multiple timers. Store target timestamps and reconcile on resume. Notify on expiry where Android permission and OS scheduling allow; show overdue timers on return. Do not promise exact background alarms. Request notification permission in context.

## Media
Capture or select photo; select local video; attach HTTPS YouTube or website URL to recipe or step. Copy selected files into app-owned storage. Preview, remove and replace. Open YouTube links in supported external app/browser; no downloading. Validate URL schemes. Handle missing files and unavailable links gracefully.

## Shopping
Generate from selected recipes and portions. Merge only matching compatible units, preserve unquantified items, allow manual edits and checked state. Group by category.

## Backup
Export versioned ZIP via Android document picker, including database-independent JSON and local media. Validate before restore; offer replace or merge with explicit duplicate handling and confirmation. Never overwrite on invalid input. Provide clear errors.

## Settings
English/Dutch, system/light/dark theme, text size, backup and restore. UI language changes immediately. Recipe text uses selected language when available, otherwise original; no automatic translation in MVP.


## Local AI import (optional, device dependent)
Import pasted text, recipe photos and user-selected authorized local videos. Offer Android share target for text/URLs; a YouTube URL is saved as a source link, not automatically analyzed. Offer paste transcript/description or select local media. Review all extracted fields before saving; mark missing quantities, times, temperatures and servings as unknown. No cloud calls or automatic fallback. See docs/11-Local-AI.md.


## Native Dart import extension
Optional online caption retrieval with explicit consent, source attribution, language selection, timestamps, cancellation and clear failure states. Manual transcript and SRT/VTT import remain available offline. Local AI extraction and review before save. See docs/15 and 16 for compliance and acceptance gates.
