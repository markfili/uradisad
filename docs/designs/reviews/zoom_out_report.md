# Stage 5: Initial Zoom Out review

*   **Target:** `docs/designs/data-contract-and-static-site.md` (full file)
*   **Reviewer:** egm-zoom-out (fresh context), with `zoom-out-standard`
*   **Goldfish context:** `CLAUDE.md`, `lib/widgets/source_card.dart`

**Conclusion:** the context and root-problem framing pass, but the design is not simple enough. The root need is one per-URL page with its own preview (lines 23–33). The plan bundles a data migration, an app rewrite, a full portal and a hook system into 38 items, and it has stale internal references.

## Findings

### Major

1.  **Scope vs. root problem (37–52, 356–661).**
    *   The root need is a per-URL page with Open Graph tags.
    *   The plan also adds an About page, an archive, a web manifest with 4 icon sizes, a sitemap, Pagefind search, analytics, the Android app migration and a 38-item list.
    *   *Fix:* ship the minimum first: IDs, validation, `events/`, note and listing pages with OG tags, and privacy. Defer the rest.
2.  **App migration has no user value, and the premise looks risky (231–238, 350, 553, 188).**
    *   "No active app installs" conflicts with the repo history: version code 3 was "already used" on Play, and in-app update work exists.
    *   Deleting the legacy files would leave any installed app stuck on stale bundled data.
    *   *Fix:* verify the claim, or keep emitting the legacy files until step 6. Alternatively, defer the migration to step 5.
3.  **Committed `site/` plus fingerprint and pre-push hook (215–219, 454–463, 498–504).**
    *   This is custom machinery to avoid a remote build.
    *   The fingerprint misses real inputs: `assets/screenshots/`, `assets/fonts/` and `assets/icon/icon.png`.
    *   *Fix:* build on Vercel, or drop the hook and rely on verification.
4.  **A second venv; reuse what exists (242, 397).**
    *   `scripts/suggest/.venv` already exists, and `generate_feature_graphic.py` already uses Pillow.
    *   *Fix:* one venv and one requirements file.
5.  **Stale and contradictory references.**
    *   Lines 160 and 217 say `assets/categories.json`, but item 2 moves it to `data/categories.json`.
    *   Lines 196 and 544 cite "decision 1" and "decision 3", but the list at 70–75 is unnumbered.
    *   Line 13 says "first three steps" while the title says "steps 1–2a".
6.  **YAGNI in the app (186, 592).**
    *   `series` and `events` ship in `catalog.json`, but the app ignores them.
    *   `UnsupportedSchemaException` and the cache-key cleanup are machinery for an app with no installs.
    *   `series.yaml` for a single series could be a plain field on the event.

### Nit

7.  **Implementation detail in the design.** Slug transliteration (366), the month-name table (452), one module per function (407–463), source line numbers (612, 617, 644), and the `--no-search`/`--serve` flags (469–472). *Fix:* state the interfaces only.
8.  **Process leakage (35).** The "Correction (2026-11-26)" note is changelog text. Remove it.
9.  **Test inconsistency (512 vs 196).** The test says the archive is hidden when there are no notes, but the design hides the home-page block, not the archive.
10. **IDs don't fix the URL-keyed caches (148).** Screenshots and OG data stay keyed by URL. State this as a known limit.
11. **Image duplication.** `source_card.dart:285-287` loads screenshots from GitHub raw. Copying them into `site/img/` duplicates that; the design should say so.
