# Data model
## Tables
- recipes: id, original_locale, title_en, title_nl, description_en, description_nl, category, cuisine, servings, prep_minutes, cook_minutes, difficulty, cover_media_id, source_url, favourite, status, created_at, updated_at.
- ingredients: id, recipe_id, position, name_en, name_nl, quantity (nullable decimal), unit, free_text, optional, notes.
- steps: id, recipe_id, position, title_en, title_nl, instruction_en, instruction_nl, timer_seconds nullable.
- step_ingredients: step_id, ingredient_id.
- media: id, recipe_id, step_id nullable, kind, relative_path nullable, url nullable, mime_type, position.
- sessions: id, recipe_id, recipe_revision, current_step, status, started_at, completed_at, notes, rating.
- session_checks: session_id, checklist_item_id, checked.
- timers: id, session_id, label, end_at, remaining_seconds, status.
- shopping_lists and shopping_items: list id, item id, name, quantity, unit, category, checked.
- history: session_id, completed_at, rating, notes.

## Rules
Cascade recipe-owned children on deletion; confirm deletion and handle active sessions. Store quantities without premature rounding; scale numeric quantities by requested/base servings, leave free text unchanged. Do not automatically convert incompatible units. Keep session snapshot or revision to prevent edits silently changing active instructions.

## Backup format
ZIP: manifest.json (schemaVersion, createdAt, appVersion), recipes.json, sessions.json, shopping.json, settings.json, media/. Export stable IDs and relative paths. Validate schema and size limits, stage import, then commit transactionally. Merge by ID with user choice on conflicts; preserve existing data until validation succeeds.


## AI import additions
import_jobs: id, input_kind, source_url nullable, local_asset_id nullable, status, created_at, error_code, draft_json nullable. Store draft data only with user consent; delete temporary inputs on cancel or after import unless explicitly retained. recipes: provenance metadata (source URL, creator if known, extraction method, reviewed_at). Use nullable quantities and servings; never encode unknown as zero. Migrate existing data without loss.
