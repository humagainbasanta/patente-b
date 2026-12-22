# Italian Road Signs — Sources, Licences & Attribution (SIG-001)

All road sign images bundled in Patente Italiano are real Italian road signs sourced from Wikimedia Commons (never AI-generated or redrawn). Only signs explicitly approved by the product owner in the local review queue are imported.

## Re-running the importer

```bash
cd tools/content
dart run bin/import_signs.dart
```

The importer reads `/Users/me/project/patente-assets/signs/signs.json` and `/Users/me/project/patente-source/db/signs/feedback.jsonl` (last decision per file wins), filters out obsolete/historic signs, resizes each PNG to 256 px (`sips -Z 256`), writes `content/signs/signs.json` and `app/assets/signs/`, and regenerates this attribution document.

## Licences

- **Public domain**: https://creativecommons.org/publicdomain/mark/1.0/
- **CC0 1.0**: https://creativecommons.org/publicdomain/zero/1.0/
- **CC BY 3.0**: https://creativecommons.org/licenses/by/3.0/
- **CC BY 4.0**: https://creativecommons.org/licenses/by/4.0/
- **CC BY-SA 3.0**: https://creativecommons.org/licenses/by-sa/3.0/
- **CC BY-SA 4.0**: https://creativecommons.org/licenses/by-sa/4.0/

## Bundled signs (0 approved · 0.00 MB)

_No signs have been approved and imported yet. Once the owner approves signs in the local review queue, re-run `dart run bin/import_signs.dart` to bundle them and populate this attribution table._
