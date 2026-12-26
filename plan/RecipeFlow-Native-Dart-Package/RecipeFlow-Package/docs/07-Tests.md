# Test plan
## Unit
- Portion scaling including fractional, zero/invalid base and free-text quantities.
- Search across both locales; compatible-unit merging only.
- Timer pause/resume and overdue reconciliation.
- Backup schema validation and path traversal rejection.

## Widget
- Recipe creation and validation, language switch, accessible labels and large text.
- Checklist progress, step navigation, empty states and missing media.

## Integration / Android device
- Create recipe with photo and video, restart offline, cook and resume after process death.
- Notification permission denied/granted; background timer expiry and reboot behavior.
- Import invalid backup leaves data intact; export/restore includes media.
- YouTube link opens externally; no network and missing handler show helpful errors.
- Screen wake lock released on exit; Android back navigation preserves session.
- Test small and large screens, light/dark, English/Dutch and low storage.

## Release gate
All critical flows pass, no data loss in restore tests, no crashes in offline cooking, accessibility review completed, signed release tested on physical Android device.


## Local AI acceptance
See docs/14-Local-AI-Tests.md. Test unsupported devices, missing model, cancellation, no network during inference, invalid outputs and user review before save.


## Transcript import tests
See docs/16 for URL validation, mocked retrieval, failure states, offline manual import, consent, language selection and real-device acceptance. No bypass or live network dependency in CI.
