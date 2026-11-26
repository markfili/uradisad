# Stage 6: Comprehension Test

*   **Target:** `docs/designs/data-contract-and-static-site.md`. FeatureRange is lines 1–355; DetailedRange is lines 356–697.
*   **Reviewer:** egm-comprehension (fresh context)
*   **Goldfish context:** `CLAUDE.md`, `lib/widgets/source_card.dart`

## Paraphrase: what this design does (FeatureRange)

HR AKTIVIZAM is a directory of 44 hand-curated Croatian and EU civic-tech listings, delivered as a Flutter Android app plus a Flutter web build on Vercel. The curator wants to share one link per event (first: ZGBit #12) instead of pasting long text lists into chat apps. That link must show its own preview in WhatsApp, Telegram and Signal. The Flutter web build can't do this, because it serves one HTML file for every URL.

The design gives each listing, series and event a stable slug ID. It replaces the bash merge with a Python build that validates references, fails on bad data, and makes the curated description beat the site's Open Graph text. The build emits:
*   one versioned `assets/catalog.json` for the app;
*   a static HTML site (catalog, listing pages, note pages, privacy, about, sitemap, Pagefind search).

The site is built locally and committed, and Vercel serves it with no build step. A pre-push hook refuses pushes whose build is stale. The Android app switches to the single file and ignores notes for now.

## Paraphrase: how it will be built (DetailedRange)

*   **Group 1 (data):** listings get IDs and the renamed `organizer`; categories move to `data/`; `series.yaml` and the `zgbit-12` note are added.
*   **Group 2 (Python build):** a package (`model`, `load`, `validate`, `export`, `site`, `fingerprint`) driven by `build.py` with `--check`, `--serve` and `--no-search`. It also adds Jinja templates, vendored Pico CSS, the pre-push hook, pytest tests and an updated `update.sh`. The bash merge scripts are deleted.
*   **Group 3:** the committed generated outputs.
*   **Group 4 (hosting):** `vercel.json` is reconfigured for static serving, and `build.sh` is deleted.
*   **Group 5 (app):** the Dart API, repository, model and tests change to read `catalog.json` and reject a higher major `schemaVersion`; `web/` is deleted.
*   **Group 6:** the docs are updated.

The verification plan covers the build, tests, hook, local preview, Vercel preview and link-preview checks.

## Findings

1.  **Major (lines 75, 196, 309, 544): references to numbered decisions that don't exist.** The text cites "decision 1" and "decision 3", but the Resolved list (70–75) is bulleted, not numbered. *Fix:* use the bullet names or number the list.
2.  **Major (lines 13, 19, 63, 247): steps 1–6 are defined only in the external `concepts_brief.md`, and the numbering is inconsistent.** The text says "first three steps", while the title says "steps 1–2a". *Fix:* put a 6-line step list inline and reconcile the numbering.
3.  **Major (lines 50, 166, 199, 479, 511): the "Iz bilježaka" block is described inconsistently.** It's "latest 2–3" in one place and "latest 3" in another. The test talks about hiding "the archive", while the table hides the home-page block. *Fix:* pick one number and name the element that is hidden.
4.  **Major (lines 217, 457–461): the fingerprint inputs are inconsistent.**
    *   The two lists differ.
    *   Line 217 still says `assets/categories.json`.
    *   Both lists omit `assets/icon/icon.png`, `assets/fonts/` and the screenshots, which are all rendered into `site/`.

    *Fix:* one authoritative input list with the new path.
5.  **Major (lines 125–126, 144, 366, 427): the OG cache, the MD5 screenshot filename and `url_mapping.txt` are used without being defined.** Item 8 points at `merge_sources.sh`'s behaviour without explaining it. *Fix:* add two sentences on how `image` is derived and that it is keyed by `url`.
6.  **Major (lines 148, 176–179, 236): the listing fields are never defined.**
    *   `by`, `organizer`, `region`, `socials`, `type`, `paths` and `categories` appear without definitions.
    *   It's unclear how `organizer` and `by` differ.

    *Fix:* add a field table for a listing.
7.  **Nit (line 150):** "out-of-scope projects" is ambiguous. *Fix:* "projects not in the catalog".
8.  **Nit (lines 213, 565):** the interaction between `cleanUrls`, `trailingSlash` and the `/privacy.html` redirect isn't explained. *Fix:* one sentence.
9.  **Nit (lines 31–44):** the "13 editorial / 31 other" and "13 listings without a path" counts are unsourced. *Fix:* cite the file or query.
10. **Nit (lines 186, 188, 592):** the app ignores `series` and `events` but gains `seenAt`, which nothing in the app uses. *Fix:* state why it's there.
11. **Nit (lines 350, 686):** "no active app installs", the "Vercel connection (MCP)" and the pre-push hook assume context the reader doesn't have. *Fix:* explain briefly or drop.
12. **Nit (lines 27–35):** the "Correction (2026-11-26)" note reads as edit history. *Fix:* remove it.
13. **Nit (CLAUDE.md alignment):** CLAUDE.md says to run scripts from `scripts/`, while the design uses repo-root paths. *Fix:* state the working directory for `update.sh`.
