# Notes in the Android app (roadmap step 5)

**Status:** Approved 2026-11-26, implemented · **Branch:** `feature/app-notes` (from `feature/static-site`)

The app starts reading `series`, `events` and `listings[].seenAt` from `assets/catalog.json`, and shows notes the way the website does (`scripts/templates/index.html`, `notes.html`, `note.html`, `listing.html`). `schemaVersion` stays 2: no field changes, the app only stops ignoring fields. The filters are not touched (step 3 replaces them).

## Model (`lib/data/note.dart`, Freezed + json_serializable)

- `Series { id, title, url, description }`.
- `Note { id, series?, title, date, url, summary, image?, items }`. JSON key `events`; `items` comes from `listings`. `date` is parsed from the ISO date string.
- `NoteItem { id?, title?, url?, blurb }`. It is either a catalog listing (`id`) or an outside project (`title` + `url`).
- `ActivismSource` gains `@Default([]) List<String> seenAt`.
- `Catalog` gains `series` and `notes` (newest first). Missing keys parse as empty lists, so an older v2 file still loads. There are helpers for listing, series and note lookup by `id`, and `notesFor(source)`, which resolves `seenAt` and skips unknown IDs.
- `image` is parsed but not shown, because event images are not bundled or served to the app yet.

## Screens

- **"Iz bilježaka" block** on the home list, above the catalog, on both mobile and desktop:
  - It shows the latest 3 note cards: the title, then "series · 12. studenoga 2026." in small text, then the summary. The date format matches the site's `hr_date`.
  - It ends with a "Sve bilješke" link.
  - It is hidden when there are no notes.
  - On mobile it goes in `SourceGrid`'s existing `header` slot. On desktop, `SourceGrid` gets the same `header` support through a `CustomScrollView` with a sliver masonry grid.
- **Notes list** (`NotesScreen`): "Bilješke", grouped by year ("2026."), using the same cards. When there are none, it shows "Još nema bilježaka."
- **Note detail** (`NoteScreen`):
  - Title, then the series and date line, then the summary, then "Stranica događanja ↗" (opens the event URL).
  - Then one card per item, in order:
    - A catalog listing shows the listing card with the note's blurb, and a tap opens the existing detail sheet or dialog.
    - An outside project shows its title with ↗ and the blurb, and a tap opens the URL.
- **"Viđeno na"** in `source_detail.dart`: one chip per note, "ZGBit #12 · 12. studenoga 2026.", and a tap opens `NoteScreen`. It is hidden when `seenAt` is empty.

## Navigation

Plain `Navigator.push` with `MaterialPageRoute`; no router is added (the app has none). The route from home is: home, then "Sve bilješke" to `NotesScreen`, then `NoteScreen`. A note card goes straight to `NoteScreen`, and so does a "Viđeno na" chip, which pushes over the sheet. Deep links (`/biljeske/<id>/`) are out of scope.

## Providers (`lib/providers/notes_provider.dart`)

`notesProvider`, `latestNotesProvider` (first 3) and `seriesByIdProvider`, all derived from `catalogProvider`. They read nothing from, and change nothing in, `filter_provider.dart`.

## Tests

- **Repository:** parsing a catalog with series, events and both item kinds; missing `series` or `events` keys; `seenAt` on listings.
- **Catalog:** notes sorted newest first; `notesFor` resolves `seenAt` and skips unknown IDs; the latest 3.
- **Widget, `NoteScreen`:** it renders the title, date line and summary, a listing card with its blurb, and an outside project; tapping the listing opens its detail.
- **Checks:** `build_runner`, `flutter analyze` and `flutter test` must all be green.

## Decided

The "Iz bilježaka" block stays visible while a search or filter is active, matching the website.
