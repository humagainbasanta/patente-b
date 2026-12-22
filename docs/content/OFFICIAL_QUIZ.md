# Official Patente A/B Quiz Bank — Attribution & Data Contract

## Attribution
**Domande e figure: Ministero delle Infrastrutture e dei Trasporti, licenza CC BY 3.0**

Official Patente A/B theory exam questions and figures are published by the
Italian Ministero delle Infrastrutture e dei Trasporti (MIT) under the
Creative Commons Attribution 3.0 Italy licence (CC BY 3.0;
see `mit.gov.it/note-legali`).

This app is an independent offline study tool and is not affiliated with or
endorsed by the Ministero delle Infrastrutture e dei Trasporti.

## Bundled Files
- Source data:
  - `content/official/quiz_ab.json` — 7,020 official Vero/Falso questions across 25 chapters (original Ministry `id` and `quesito_id` preserved).
  - `content/official/chapters.json` — 25 chapter definitions with Italian display titles, short English titles, and draft Nepali titles (`review: "draft"`).
- Bundled Flutter assets:
  - `app/assets/official/quiz_ab.json` (byte-identical to `content/official/quiz_ab.json`)
  - `app/assets/official/chapters.json` (byte-identical to `content/official/chapters.json`)
  - `app/assets/official/figures/*.jpg` — all 407 official figures referenced by `quiz_ab.json`.

## Validation
`cd tools/content && dart run bin/build_pack.dart --check` validates:
1. Exactly 25 chapters exist in both `chapters.json` and `quiz_ab.json`, with every question mapped to a declared chapter.
2. Every question has a unique integer `id`, non-empty Italian `text`, and a valid Vero/Falso `answer` (`true`/`false` or `1`/`0`).
3. Every non-null `figure` reference resolves to an existing `.jpg` file in `app/assets/official/figures/`.
4. Bundled `app/assets/official/quiz_ab.json` and `app/assets/official/chapters.json` match `content/official/` byte-for-byte.

## Learner Progress
Attempts on official questions are stored in the existing local Drift SQLite
learner store using stable card IDs (`quiz_ab:<question_id>`), so they work
100% offline and participate automatically in local export/import and reset.
