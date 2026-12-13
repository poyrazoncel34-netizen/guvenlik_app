# Store Screenshots

Canonical Google Play upload path: `store/screenshots/android/final/`.

The non-final files under `store/screenshots/android/` are retained as source/reference captures. Do not upload them unless the final folder is intentionally regenerated and this README is updated.

## Android Upload Set

Use exactly these files unless a new reviewed final set replaces them:

| Upload order | File |
| --- | --- |
| 1 | `store/screenshots/android/final/01_home_locked_panic.png` |
| 2 | `store/screenshots/android/final/02_contacts.png` |
| 3 | `store/screenshots/android/final/03_settings_legal.png` |
| 4 | `store/screenshots/android/final/04_map.png` |

Reshoot required before the next upload: `01_home_locked_panic.png` was captured
while Panic/SOS was still Pro-gated and shows a "PRO SOS" badge and
"Panik/SOS özelliği KoruBeni Pro ile açılır". Panic/SOS is free for every user
since 2026-12-12 (`FeatureAccessMatrix`). Capture a new home screen from a
DEBUG build with the free SOS button visible (`scripts/capture_screenshots.sh`),
replace the file under `final/`, and only then upload. Status: NEEDS_OPERATOR_ACTION.

Play requirements:

- Minimum 2, maximum 8 screenshots.
- Recommended phone sizes: 1080x1920 or 1080x2340.
- Format: PNG or JPEG.
- Feature graphic: prepare or verify the 1024x500 asset in Play Console before release.
- Store icon: use a 512x512 PNG.

## Manual PII Review

Before upload, operator must review every final screenshot for:

- no real names
- no real phone numbers
- no real emails
- no precise home/work address
- no sensitive map coordinates
- no private account data
- no accidental personal profile info

Status: NEEDS_OPERATOR_ACTION until reviewed and evidenced. Emulator output is not accepted as release evidence.
